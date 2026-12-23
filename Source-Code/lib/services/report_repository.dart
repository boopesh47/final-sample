import '../models/authority.dart';
import '../models/obstacle_report.dart';

/// Small key/value preferences abstraction so tests and the app share one API.
abstract class AppPreferences {
  String? getString(String key);
  Future<void> setString(String key, String value);
  Future<void> remove(String key);
}

/// Persistence boundary; a municipal HTTP API can replace the local adapter later.
abstract class ReportRepository {
  Future<List<ObstacleReport>> loadReports();
  Future<void> saveReports(List<ObstacleReport> reports);
  Future<List<Authority>> loadAuthorities();
  Future<void> resetToSampleData();
}
