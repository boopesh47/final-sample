import 'dart:convert';

import 'package:access_map/core/constants/seed_data.dart';
import 'package:access_map/models/authority.dart';
import 'package:access_map/models/obstacle_report.dart';
import 'package:access_map/services/report_repository.dart';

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
