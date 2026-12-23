import 'authority.dart';
import 'obstacle_report.dart';

/// Sorting options for the city-wide fix-rate board.
enum FixRateSort {
  fixRate(label: 'Fix rate'),
  totalReports(label: 'Total reports'),
  avgDays(label: 'Avg. days to fix');

  const FixRateSort({required this.label});
  final String label;
}

/// Fix performance for one municipal ward.
class WardFixStats {
  const WardFixStats({
    required this.ward,
    required this.authorityName,
    required this.totalReports,
    required this.fixedCount,
    required this.openCount,
    required this.fixRatePercent,
    required this.avgDaysToFix,
  });

  final String ward;
  final String authorityName;
  final int totalReports;
  final int fixedCount;
  final int openCount;
  final double fixRatePercent;
  final double avgDaysToFix;
}

/// Resolution performance for one barrier category.
class CategoryFixStats {
  const CategoryFixStats({
    required this.category,
    required this.totalReports,
    required this.fixedCount,
    required this.fixRatePercent,
  });

  final ObstacleCategory category;
  final int totalReports;
  final int fixedCount;
  final double fixRatePercent;
}

/// City-wide aggregation powering the public fix-rate board.
class FixRateSummary {
  const FixRateSummary({
    required this.totalReports,
    required this.fixedCount,
    required this.openCount,
    required this.fixRatePercent,
    required this.wardStats,
    required this.categoryStats,
  });

  final int totalReports;
  final int fixedCount;
  final int openCount;
  final double fixRatePercent;
  final List<WardFixStats> wardStats;
  final List<CategoryFixStats> categoryStats;

  factory FixRateSummary.fromReports(
    List<ObstacleReport> reports,
    List<Authority> authorities,
  ) {
    final fixed = reports.where((r) => r.status == ReportStatus.fixed).toList();
    final wardNames = <String>{...reports.map((r) => r.ward), ...authorities.expand((a) => a.wards)};

    final wardStats = wardNames.map((ward) {
      final inWard = reports.where((r) => r.ward == ward).toList();
      final wardFixed = inWard.where((r) => r.status == ReportStatus.fixed).toList();
      final authorityName = _dominantAuthority(inWard, authorities, ward);
      final days = wardFixed
          .map((r) => r.updatedAt.difference(r.createdAt).inMinutes / (24 * 60))
          .where((d) => d >= 0)
          .toList();
      final avgDays = days.isEmpty
          ? 0.0
          : (days.reduce((a, b) => a + b) / days.length * 10).roundToDouble() / 10;
      return WardFixStats(
        ward: ward,
        authorityName: authorityName,
        totalReports: inWard.length,
        fixedCount: wardFixed.length,
        openCount: inWard.length - wardFixed.length,
        fixRatePercent: _percent(wardFixed.length, inWard.length),
        avgDaysToFix: avgDays,
      );
    }).toList();

    final categoryStats = ObstacleCategory.values.map((category) {
      final inCategory = reports.where((r) => r.category == category).toList();
      final categoryFixed =
          inCategory.where((r) => r.status == ReportStatus.fixed).length;
      return CategoryFixStats(
        category: category,
        totalReports: inCategory.length,
        fixedCount: categoryFixed,
        fixRatePercent: _percent(categoryFixed, inCategory.length),
      );
    }).toList();

    return FixRateSummary(
      totalReports: reports.length,
      fixedCount: fixed.length,
      openCount: reports.length - fixed.length,
      fixRatePercent: _percent(fixed.length, reports.length),
      wardStats: wardStats,
      categoryStats: categoryStats,
    );
  }

  List<WardFixStats> sortedWards(FixRateSort sort) {
    final copy = List<WardFixStats>.from(wardStats);
    copy.sort((a, b) {
      switch (sort) {
        case FixRateSort.fixRate:
          final rate = b.fixRatePercent.compareTo(a.fixRatePercent);
          if (rate != 0) return rate;
          final volume = b.totalReports.compareTo(a.totalReports);
          if (volume != 0) return volume;
          return a.ward.compareTo(b.ward);
        case FixRateSort.totalReports:
          final volume = b.totalReports.compareTo(a.totalReports);
          if (volume != 0) return volume;
          return b.fixRatePercent.compareTo(a.fixRatePercent);
        case FixRateSort.avgDays:
          final aNoFixes = a.fixedCount == 0;
          final bNoFixes = b.fixedCount == 0;
          if (aNoFixes != bNoFixes) return aNoFixes ? 1 : -1;
          final days = a.avgDaysToFix.compareTo(b.avgDaysToFix);
          if (days != 0) return days;
          return b.fixRatePercent.compareTo(a.fixRatePercent);
      }
    });
    return copy;
  }

  static double _percent(int part, int total) {
    if (total == 0) return 0;
    return (part / total * 1000).roundToDouble() / 10;
  }

  static String _dominantAuthority(
    List<ObstacleReport> reports,
    List<Authority> authorities,
    String ward,
  ) {
    if (reports.isEmpty) {
      for (final authority in authorities) {
        if (authority.wards.contains(ward)) return authority.name;
      }
      return 'Civic Ward Office';
    }
    final counts = <String, int>{};
    for (final report in reports) {
      counts[report.authorityId] = (counts[report.authorityId] ?? 0) + 1;
    }
    final topId = counts.entries.reduce((a, b) => a.value >= b.value ? a : b).key;
    for (final authority in authorities) {
      if (authority.id == topId) return authority.name;
    }
    return 'Multiple authorities';
  }
}
