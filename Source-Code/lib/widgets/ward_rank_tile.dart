import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';
import '../models/fix_rate_stats.dart';

/// Leaderboard row for one ward's fix rate.
class WardRankTile extends StatelessWidget {
  const WardRankTile({
    super.key,
    required this.rank,
    required this.stats,
  });

  final int rank;
  final WardFixStats stats;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final medalColor = rank == 1
        ? const Color(0xFFC79100)
        : rank == 2
            ? const Color(0xFF6E7B8B)
            : rank == 3
                ? const Color(0xFF9C5A2B)
                : scheme.primary;

    return Semantics(
      label: 'Rank $rank, ${stats.ward}, ${stats.fixRatePercent}% fixed, '
          '${stats.fixedCount} of ${stats.totalReports} reports, '
          'average ${stats.avgDaysToFix} days to fix, ${stats.authorityName}',
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: medalColor.withValues(alpha: 0.14),
                  shape: BoxShape.circle,
                  border: Border.all(color: medalColor),
                ),
                child: Center(
                  child: Text(
                    '$rank',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      color: medalColor,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      stats.ward,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      stats.authorityName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 11,
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${stats.fixedCount}/${stats.totalReports} fixed - '
                      '${stats.openCount} open - avg ${stats.avgDaysToFix}d',
                      style: TextStyle(
                        fontSize: 11,
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    '${stats.fixRatePercent}%',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: stats.fixRatePercent >= 60
                          ? AppTheme.success
                          : AppTheme.warning,
                    ),
                  ),
                  const SizedBox(height: 5),
                  SizedBox(
                    width: 58,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(5),
                      child: LinearProgressIndicator(
                        value: (stats.fixRatePercent / 100).clamp(0.0, 1.0),
                        minHeight: 7,
                        backgroundColor: scheme.surfaceContainerHighest,
                        color: stats.fixRatePercent >= 60
                            ? AppTheme.success
                            : AppTheme.warning,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
