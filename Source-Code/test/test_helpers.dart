import 'dart:convert';

import 'package:access_map/core/constants/seed_data.dart';
import 'package:access_map/models/authority.dart';
import 'package:access_map/models/obstacle_report.dart';
import 'package:access_map/services/report_repository.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

/// Gives widget tests a phone-sized viewport so mobile layouts render fully.
void setPhoneViewport(WidgetTester tester, {Size size = const Size(412, 915)}) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
}

/// Returns at most one match without throwing when nothing matches yet.
/// Useful as a target for [WidgetTester.scrollUntilVisible].
Finder firstOrNone(Finder base) => _FirstOrNoneFinder(base);

class _FirstOrNoneFinder extends Finder {
  _FirstOrNoneFinder(this.base);

  final Finder base;

  @override
  String get description => 'first ${base.description}';

  @override
  Iterable<Element> findInCandidates(Iterable<Element> candidates) =>
      base.evaluate().take(1);
}

/// In-memory preferences for widget and unit tests (no platform channels).
class InMemoryPreferences implements AppPreferences {
  final Map<String, String> _values = {};

  @override
  String? getString(String key) => _values[key];

  @override
  Future<void> setString(String key, String value) async {
    _values[key] = value;
  }

  @override
  Future<void> remove(String key) async {
    _values.remove(key);
  }
}

/// In-memory repository seeded with sample data for tests.
class InMemoryRepository implements ReportRepository {
  InMemoryRepository({List<ObstacleReport>? reports})
      : _reports = reports ?? SeedData.buildReports();

  List<ObstacleReport> _reports;

  @override
  Future<List<ObstacleReport>> loadReports() async => List.unmodifiable(_reports);

  @override
  Future<void> saveReports(List<ObstacleReport> reports) async {
    // Round-trip through JSON to exercise the same serialization as production.
    final encoded = jsonEncode(reports.map((r) => r.toJson()).toList());
    final decoded = jsonDecode(encoded) as List<dynamic>;
    _reports = decoded
        .map((e) => ObstacleReport.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<List<Authority>> loadAuthorities() async =>
      List.unmodifiable(SeedData.authorities);

  @override
  Future<void> resetToSampleData() async {
    _reports = SeedData.buildReports();
  }
}
