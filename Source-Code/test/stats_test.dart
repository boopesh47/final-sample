import 'package:access_map/app.dart';
import 'package:access_map/core/constants/seed_data.dart';
import 'package:access_map/models/fix_rate_stats.dart';
import 'package:access_map/models/obstacle_report.dart';
import 'package:access_map/state/access_map_controller.dart';
import 'package:access_map/widgets/fix_rate_bar_chart.dart';
import 'package:flutter/material.dart';
import 'package:access_map/widgets/ward_rank_tile.dart';
import 'package:flutter_test/flutter_test.dart';

import 'test_helpers.dart';

ObstacleReport _makeReport({
  required String id,
  required String ward,
  required ReportStatus status,
  int daysToUpdate = 2,
  ObstacleCategory category = ObstacleCategory.brokenRamp,
}) {
  final created = DateTime.utc(2026, 12, 1, 10);
  return ObstacleReport(
    id: id,
    category: category,
    title: 'Barrier $id',
    description: 'Sample barrier for statistics test',
    severity: ReportSeverity.high,
    ward: ward,
    address: 'Test street',
    latitude: 28.6,
    longitude: 77.2,
    authorityId: 'auth-street-access',
    status: status,
    createdAt: created,
    updatedAt: created.add(Duration(days: daysToUpdate)),
    confirmations: 0,
    isMine: false,
    timeline: [
      StatusEvent(
        status: status,
        timestamp: created.add(Duration(days: daysToUpdate)),
        note: 'Test event',
        updatedBy: 'Test',
      ),
    ],
  );
}

void main() {
  group('FixRateSummary', () {
    test('handles empty report lists without dividing by zero', () {
      final summary = FixRateSummary.fromReports(const [], SeedData.authorities);
      expect(summary.totalReports, 0);
      expect(summary.fixedCount, 0);
      expect(summary.fixRatePercent, 0);
      expect(summary.categoryStats, hasLength(ObstacleCategory.values.length));
      expect(summary.wardStats.every((w) => w.fixRatePercent == 0), isTrue);
    });

    test('computes city, ward and category fix rates and average days', () {
      final reports = [
        _makeReport(id: 'A', ward: 'Central Ward', status: ReportStatus.fixed, daysToUpdate: 4),
        _makeReport(id: 'B', ward: 'Central Ward', status: ReportStatus.fixed, daysToUpdate: 6),
        _makeReport(id: 'C', ward: 'Central Ward', status: ReportStatus.inProgress),
        _makeReport(id: 'D', ward: 'Eastgate Ward', status: ReportStatus.submitted),
        _makeReport(
          id: 'E',
          ward: 'Eastgate Ward',
          status: ReportStatus.fixed,
          daysToUpdate: 2,
          category: ObstacleCategory.outOfOrderLift,
        ),
      ];
      final summary = FixRateSummary.fromReports(reports, SeedData.authorities);

      expect(summary.totalReports, 5);
      expect(summary.fixedCount, 3);
      expect(summary.openCount, 2);
      expect(summary.fixRatePercent, 60);

      final central = summary.wardStats.firstWhere((w) => w.ward == 'Central Ward');
      expect(central.totalReports, 3);
      expect(central.fixedCount, 2);
      expect(central.fixRatePercent, 66.7);
      expect(central.avgDaysToFix, 5);

      final lift = summary.categoryStats.firstWhere(
        (c) => c.category == ObstacleCategory.outOfOrderLift,
      );
      expect(lift.totalReports, 1);
      expect(lift.fixRatePercent, 100);
    });

    test('sorts wards by fix rate, report volume and average days', () {
      final reports = [
        _makeReport(id: 'A', ward: 'Central Ward', status: ReportStatus.fixed, daysToUpdate: 10),
        _makeReport(id: 'B', ward: 'Central Ward', status: ReportStatus.fixed, daysToUpdate: 10),
        _makeReport(id: 'C', ward: 'Central Ward', status: ReportStatus.submitted),
        _makeReport(id: 'D', ward: 'Northside Ward', status: ReportStatus.fixed, daysToUpdate: 1),
        _makeReport(id: 'F', ward: 'Northside Ward', status: ReportStatus.fixed, daysToUpdate: 1),
        _makeReport(id: 'G', ward: 'Central Ward', status: ReportStatus.submitted),
      ];
      final summary = FixRateSummary.fromReports(reports, SeedData.authorities);

      final byRate = summary.sortedWards(FixRateSort.fixRate);
      expect(byRate.first.ward, 'Northside Ward');

      final byVolume = summary.sortedWards(FixRateSort.totalReports);
      expect(byVolume.first.ward, 'Central Ward');

      final byDays = summary.sortedWards(FixRateSort.avgDays);
      expect(byDays.first.avgDaysToFix, 1);
    });
  });

  testWidgets('fix-rate board renders hero, chart and sortable leaderboard', (tester) async {
    final controller = AccessMapController(
      repository: InMemoryRepository(),
      preferences: InMemoryPreferences(),
    );
    await controller.initialize();
    setPhoneViewport(tester);
    await tester.pumpWidget(AccessMapApp(controller: controller));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Board'));
    await tester.pumpAndSettle();

    expect(find.text('Fix-rate board'), findsOneWidget);
    expect(find.text('Overall city fix rate'), findsOneWidget);
    for (var i = 0; i < 12 && find.text('Resolution by barrier category').evaluate().isEmpty; i++) {
      await tester.drag(find.byType(Scrollable).first, const Offset(0, -350));
      await tester.pumpAndSettle();
    }
    expect(find.text('Resolution by barrier category'), findsOneWidget);
    expect(find.byType(FixRateBarChart), findsOneWidget);

    for (var i = 0; i < 12 && find.text('Sort: Total reports').evaluate().isEmpty; i++) {
      await tester.drag(find.byType(Scrollable).first, const Offset(0, -350));
      await tester.pumpAndSettle();
    }
    expect(find.text('Ward leaderboard'), findsOneWidget);
    expect(find.byType(WardRankTile), findsWidgets);
    expect(find.text('Sort: Total reports'), findsOneWidget);

    await tester.tap(find.text('Sort: Total reports'));
    await tester.pumpAndSettle();
    expect(controller.sort, FixRateSort.totalReports);
    expect(controller.fixRateSummary.sortedWards(controller.sort),
        hasLength(SeedData.wards.length));
  });
}
