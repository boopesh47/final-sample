import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../core/constants/seed_data.dart';
import '../models/authority.dart';
import '../models/obstacle_report.dart';
import 'report_repository.dart';

/// SharedPreferences-backed implementation of [AppPreferences].
class SharedPreferencesStore implements AppPreferences {
  const SharedPreferencesStore(this._prefs);

  final SharedPreferences _prefs;

  static Future<SharedPreferencesStore> create() async {
    return SharedPreferencesStore(await SharedPreferences.getInstance());
  }

  @override
  String? getString(String key) => _prefs.getString(key);

  @override
  Future<void> setString(String key, String value) => _prefs.setString(key, value);

  @override
  Future<void> remove(String key) => _prefs.remove(key);
}

/// Offline-first JSON store that seeds sample city data on first launch.
class LocalReportRepository implements ReportRepository {
  LocalReportRepository({required AppPreferences preferences})
      : _preferences = preferences;

  static const String reportsKey = 'access_map_reports_v1';

  final AppPreferences _preferences;
  List<ObstacleReport>? _cache;

  @override
  Future<List<ObstacleReport>> loadReports() async {
    if (_cache != null) return List.unmodifiable(_cache!);

    final raw = _preferences.getString(reportsKey);
    if (raw != null && raw.isNotEmpty) {
      try {
        final decoded = jsonDecode(raw) as List<dynamic>;
        _cache = decoded
            .whereType<Map<String, dynamic>>()
            .map(ObstacleReport.fromJson)
            .toList();
        return List.unmodifiable(_cache!);
      } catch (_) {
        // Corrupt snapshot: fall back to sample seed data.
      }
    }
    _cache = SeedData.buildReports();
    await saveReports(_cache!);
    return List.unmodifiable(_cache!);
  }

  @override
  Future<void> saveReports(List<ObstacleReport> reports) async {
    _cache = List<ObstacleReport>.from(reports);
    final encoded = jsonEncode(reports.map((r) => r.toJson()).toList());
    await _preferences.setString(reportsKey, encoded);
  }

  @override
  Future<List<Authority>> loadAuthorities() async {
    return List.unmodifiable(SeedData.authorities);
  }

  @override
  Future<void> resetToSampleData() async {
    await _preferences.remove(reportsKey);
    _cache = null;
    await loadReports();
  }
}
