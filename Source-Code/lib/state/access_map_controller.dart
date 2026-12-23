import 'package:flutter/material.dart';

import '../models/authority.dart';
import '../models/fix_rate_stats.dart';
import '../models/obstacle_report.dart';
import '../services/authority_router.dart';
import '../services/report_repository.dart';

/// Single state holder for reports, filters, sync status and theme mode.
class AccessMapController extends ChangeNotifier {
  AccessMapController({
    required this.repository,
    AppPreferences? preferences,
  }) : _preferences = preferences;

  static const String themeKey = 'access_map_theme_mode';
  static const String offlineKey = 'access_map_offline_mode';

  final ReportRepository repository;
  final AppPreferences? _preferences;

  List<ObstacleReport> _reports = [];
  List<Authority> _authorities = [];
  bool _isLoading = true;
  bool _offlineMode = false;
  ThemeMode _themeMode = ThemeMode.system;
  String _searchQuery = '';
  ObstacleCategory? _categoryFilter;
  ReportStatus? _statusFilter;
  FixRateSort _sort = FixRateSort.fixRate;

  List<ObstacleReport> get reports => List.unmodifiable(_reports);
  List<Authority> get authorities => List.unmodifiable(_authorities);
  bool get isLoading => _isLoading;
  bool get offlineMode => _offlineMode;
  ThemeMode get themeMode => _themeMode;
  String get searchQuery => _searchQuery;
  ObstacleCategory? get categoryFilter => _categoryFilter;
  ReportStatus? get statusFilter => _statusFilter;
  FixRateSort get sort => _sort;

  AuthorityRouter get router => AuthorityRouter(_authorities);
  FixRateSummary get fixRateSummary =>
      FixRateSummary.fromReports(_reports, _authorities);

  List<ObstacleReport> get filteredReports {
    final query = _searchQuery.trim().toLowerCase();
    final list = _reports.where((report) {
      if (_categoryFilter != null && report.category != _categoryFilter) {
        return false;
      }
      if (_statusFilter != null && report.status != _statusFilter) {
        return false;
      }
      if (query.isEmpty) return true;
      return report.title.toLowerCase().contains(query) ||
          report.description.toLowerCase().contains(query) ||
          report.ward.toLowerCase().contains(query) ||
          report.address.toLowerCase().contains(query) ||
          report.id.toLowerCase().contains(query);
    }).toList()
      ..sort((a, b) {
        final bySeverity = b.severity.rank.compareTo(a.severity.rank);
        return b.createdAt.compareTo(a.createdAt) != 0
            ? b.createdAt.compareTo(a.createdAt)
            : bySeverity;
      });
    return List.unmodifiable(list);
  }

  List<ObstacleReport> get myReports {
    final list = _reports.where((r) => r.isMine).toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return List.unmodifiable(list);
  }

  List<ObstacleReport> get queuedReports {
    final list = _reports
        .where((r) => r.status == ReportStatus.queuedOffline)
        .toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return List.unmodifiable(list);
  }

  Future<void> initialize() async {
    _themeMode = _readThemeMode(_preferences?.getString(themeKey));
    _offlineMode = _preferences?.getString(offlineKey) == 'true';
    _reports = List<ObstacleReport>.from(await repository.loadReports());
    _authorities = await repository.loadAuthorities();
    _isLoading = false;
    notifyListeners();
  }

  Future<ObstacleReport> submitReport({
    required ObstacleCategory category,
    required String title,
    required String description,
    required ReportSeverity severity,
    required String ward,
    required String address,
    required double latitude,
    required double longitude,
    String? photoDataBase64,
  }) async {
    final now = DateTime.now();
    final authority = router.resolve(category: category, ward: ward);
    final status = _offlineMode ? ReportStatus.queuedOffline : ReportStatus.submitted;
    final report = ObstacleReport(
      id: _nextId(),
      category: category,
      title: title.trim(),
      description: description.trim(),
      severity: severity,
      ward: ward,
      address: address.trim(),
      latitude: latitude,
      longitude: longitude,
      photoDataBase64: photoDataBase64,
      authorityId: authority.id,
      status: status,
      createdAt: now,
      updatedAt: now,
      confirmations: 0,
      isMine: true,
      timeline: [
        StatusEvent(
          status: status,
          timestamp: now,
          note: _offlineMode
              ? 'Saved on this device; use Sync Now in Activity to dispatch.'
              : 'Sent to ${authority.name} (simulated dispatch).',
          updatedBy: 'You',
        ),
      ],
    );
    _reports = [report, ..._reports];
    await _persist();
    return report;
  }

  Future<void> confirmStillBlocked(String id) async {
    final index = _indexById(id);
    if (index < 0) return;
    final report = _reports[index];
    _reports[index] = report.copyWith(
      confirmations: report.confirmations + 1,
      updatedAt: DateTime.now(),
    );
    await _persist();
  }

  Future<void> verifyFixed(String id) async {
    await updateStatus(id, ReportStatus.fixed,
        note: 'Community member verified the barrier has been removed.',
        updatedBy: 'Community verification');
  }

  Future<void> updateStatus(
    String id,
    ReportStatus status, {
    String? note,
    String updatedBy = 'Authority portal (simulated)',
  }) async {
    final index = _indexById(id);
    if (index < 0) return;
    final now = DateTime.now();
    final report = _reports[index];
    final event = StatusEvent(
      status: status,
      timestamp: now,
      note: note ?? 'Status set to ${status.label} for testing.',
      updatedBy: updatedBy,
    );
    _reports[index] = report.copyWith(
      status: status,
      updatedAt: now,
      timeline: [...report.timeline, event],
    );
    await _persist();
  }

  /// Flushes locally queued reports to "Submitted" (no real municipal backend).
  Future<int> syncNow() async {
    final now = DateTime.now();
    var synced = 0;
    _reports = _reports.map((report) {
      if (report.status != ReportStatus.queuedOffline) return report;
      synced++;
      final authority = router.byId(report.authorityId);
      return report.copyWith(
        status: ReportStatus.submitted,
        updatedAt: now,
        timeline: [
          ...report.timeline,
          StatusEvent(
            status: ReportStatus.submitted,
            timestamp: now,
            note: 'Synced to ${authority.name} (simulated dispatch).',
            updatedBy: 'AccessMap sync',
          ),
        ],
      );
    }).toList();
    if (synced > 0) await _persist();
    return synced;
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    _themeMode = mode;
    await _preferences?.setString(themeKey, _writeThemeMode(mode));
    notifyListeners();
  }

  Future<void> setOfflineMode(bool value) async {
    _offlineMode = value;
    await _preferences?.setString(offlineKey, value.toString());
    notifyListeners();
  }

  Future<void> resetSampleData() async {
    await repository.resetToSampleData();
    _reports = List<ObstacleReport>.from(await repository.loadReports());
    _authorities = await repository.loadAuthorities();
    _searchQuery = '';
    _categoryFilter = null;
    _statusFilter = null;
    notifyListeners();
  }

  void setSearchQuery(String value) {
    _searchQuery = value;
    notifyListeners();
  }

  void setCategoryFilter(ObstacleCategory? category) {
    _categoryFilter = category;
    notifyListeners();
  }

  void setStatusFilter(ReportStatus? status) {
    _statusFilter = status;
    notifyListeners();
  }

  void clearFilters() {
    _searchQuery = '';
    _categoryFilter = null;
    _statusFilter = null;
    notifyListeners();
  }

  void setSort(FixRateSort sort) {
    _sort = sort;
    notifyListeners();
  }

  ObstacleReport? reportById(String id) {
    final index = _indexById(id);
    return index < 0 ? null : _reports[index];
  }

  Authority authorityFor(ObstacleReport report) => router.byId(report.authorityId);

  int _indexById(String id) => _reports.indexWhere((r) => r.id == id);

  String _nextId() {
    final year = DateTime.now().year;
    final maxNumber = _reports
        .map((r) => int.tryParse(r.id.split('-').last) ?? 0)
        .fold<int>(0, (max, value) => value > max ? value : max);
    return 'AM-$year-${(maxNumber + 1).toString().padLeft(3, '0')}';
  }

  Future<void> _persist() async {
    await repository.saveReports(_reports);
    notifyListeners();
  }

  static String _writeThemeMode(ThemeMode mode) {
    switch (mode) {
      case ThemeMode.light:
        return 'light';
      case ThemeMode.dark:
        return 'dark';
      case ThemeMode.system:
        return 'system';
    }
  }

  static ThemeMode _readThemeMode(String? value) {
    switch (value) {
      case 'light':
        return ThemeMode.light;
      case 'dark':
        return ThemeMode.dark;
      default:
        return ThemeMode.system;
    }
  }
}
