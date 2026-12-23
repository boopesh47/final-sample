import 'dart:convert';

import 'package:access_map/core/constants/seed_data.dart';
import 'package:access_map/models/authority.dart';
import 'package:access_map/models/obstacle_report.dart';
import 'package:access_map/services/authority_router.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('ObstacleReport JSON', () {
    test('round-trips every field including timeline and photo data', () {
      final created = DateTime.utc(2026, 12, 1, 9, 30);
      final updated = DateTime.utc(2026, 12, 3, 14, 0);
      final original = ObstacleReport(
        id: 'AM-2026-900',
        category: ObstacleCategory.missingTactilePaving,
        title: 'Missing tactile tiles',
        description: 'Crossing edge has no warning paving.',
        severity: ReportSeverity.high,
        ward: 'Central Ward',
        address: 'Main Street crossing',
        latitude: 28.6139,
        longitude: 77.2090,
        photoDataBase64: 'aGVsbG8=',
        authorityId: 'auth-street-access',
        status: ReportStatus.inProgress,
        createdAt: created,
        updatedAt: updated,
        confirmations: 5,
        isMine: true,
        timeline: [
          StatusEvent(
            status: ReportStatus.submitted,
            timestamp: created,
            note: 'Sent to authority',
            updatedBy: 'You',
          ),
          StatusEvent(
            status: ReportStatus.inProgress,
            timestamp: updated,
            note: 'Repairs scheduled',
            updatedBy: 'Street Access & Ramp Unit',
          ),
        ],
      );

      final decoded = ObstacleReport.fromJson(
        jsonDecode(jsonEncode(original.toJson())) as Map<String, dynamic>,
      );

      expect(decoded.id, original.id);
      expect(decoded.category, ObstacleCategory.missingTactilePaving);
      expect(decoded.severity, ReportSeverity.high);
      expect(decoded.status, ReportStatus.inProgress);
      expect(decoded.photoDataBase64, 'aGVsbG8=');
      expect(decoded.latitude, closeTo(28.6139, 0.0001));
      expect(decoded.longitude, closeTo(77.2090, 0.0001));
      expect(decoded.confirmations, 5);
      expect(decoded.isMine, isTrue);
      expect(decoded.timeline, hasLength(2));
      expect(decoded.timeline.last.note, 'Repairs scheduled');
      expect(decoded.createdAt, created);
      expect(decoded.updatedAt, updated);
    });

    test('falls back safely for unknown enum ids and malformed values', () {
      final decoded = ObstacleReport.fromJson({
        'id': 'AM-2026-901',
        'category': 'unknownCategory',
        'severity': 'unknownSeverity',
        'status': 'unknownStatus',
        'photoDataBase64': null,
        'timeline': ['bad entry'],
      });
      expect(decoded.category, ObstacleCategory.brokenRamp);
      expect(decoded.severity, ReportSeverity.medium);
      expect(decoded.status, ReportStatus.submitted);
      expect(decoded.timeline, isEmpty);
    });
  });

  group('Authority JSON and routing', () {
    test('authority round-trips handled categories', () {
      final authority = SeedData.authorities.first;
      final decoded = Authority.fromJson(authority.toJson());
      expect(decoded.id, authority.id);
      expect(decoded.name, authority.name);
      expect(decoded.handledCategories, authority.handledCategories);
      expect(decoded.wards, authority.wards);
    });

    test('routes by category and ward', () {
      final router = AuthorityRouter(SeedData.authorities);

      expect(
        router.resolve(
          category: ObstacleCategory.brokenRamp,
          ward: 'Central Ward',
        ).id,
        'auth-street-access',
      );
      expect(
        router.resolve(
          category: ObstacleCategory.brokenRamp,
          ward: 'Riverside Ward',
        ).id,
        'auth-south-access',
      );
      expect(
        router.resolve(
          category: ObstacleCategory.blockedFootpath,
          ward: 'Hillcrest Ward',
        ).id,
        'auth-footpaths',
      );
      expect(
        router.resolve(
          category: ObstacleCategory.outOfOrderLift,
          ward: 'Eastgate Ward',
        ).id,
        'auth-lifts',
      );
      expect(
        router.resolve(
          category: ObstacleCategory.brokenRamp,
          ward: 'Unlisted Ward',
        ).id,
        'auth-street-access',
      );
      expect(router.byId('does-not-exist').id, 'auth-civic');
    });
  });

  group('Seed data', () {
    test('covers all categories, wards and open/fixed statuses', () {
      final reports = SeedData.buildReports(now: DateTime(2026, 12, 20));
      expect(reports.length, greaterThanOrEqualTo(12));
      expect(
        reports.map((r) => r.category).toSet(),
        ObstacleCategory.values.toSet(),
      );
      expect(reports.map((r) => r.ward).toSet(), SeedData.wards.toSet());
      expect(reports.any((r) => r.status == ReportStatus.fixed), isTrue);
      expect(reports.any((r) => r.status.isOpen), isTrue);
      expect(reports.every((r) => r.timeline.isNotEmpty), isTrue);
      expect(reports.every((r) => !r.isMine), isTrue);
    });
  });
}
