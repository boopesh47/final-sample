import 'package:flutter/material.dart';

import '../core/widgets/category_icon.dart';
import '../models/fix_rate_stats.dart';

/// Accessible horizontal bar chart of resolution rate by barrier category.
class FixRateBarChart extends StatelessWidget {
  const FixRateBarChart({super.key, required this.stats});

  final List<CategoryFixStats> stats;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Column(
      children: [
        for (final stat in stats) ...[
          Semantics(
            label: '${stat.category.label}: ${stat.fixRatePercent}% fixed, '
                '${stat.fixedCount} of ${stat.totalReports} reports',
            child: Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Row(
                children: [
                  CategoryIcon(category: stat.category, size: 34, iconSize: 18),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                stat.category.shortLabel,
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            Text(
                              '${stat.fixRatePercent}%',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w800,
                                color: stat.category.color,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(6),
                          child: SizedBox(
                            height: 10,
                            child: LinearProgressIndicator(
                              value: (stat.fixRatePercent / 100).clamp(0.0, 1.0),
                              backgroundColor:
                                  scheme.surfaceContainerHighest,
                              color: stat.category.color,
                            ),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${stat.fixedCount} of ${stat.totalReports} fixed',
                          style: TextStyle(
                            fontSize: 10,
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }
}
