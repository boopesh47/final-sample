import 'package:flutter/material.dart';

import '../core/constants/seed_data.dart';
import '../core/theme/app_theme.dart';
import '../core/widgets/metric_card.dart';
import '../models/fix_rate_stats.dart';
import '../state/access_map_controller.dart';
import '../widgets/fix_rate_bar_chart.dart';
import '../widgets/ward_rank_tile.dart';

/// Tab 3: city-wide fix-rate board with category breakdown and ward leaderboard.
class FixRateBoardScreen extends StatelessWidget {
  const FixRateBoardScreen({super.key, required this.controller});

  final AccessMapController controller;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        final summary = controller.fixRateSummary;
        final sortedWards = summary.sortedWards(controller.sort);
        final scheme = Theme.of(context).colorScheme;

        return CustomScrollView(
          slivers: [
            SliverAppBar(
              expandedHeight: 124,
              pinned: true,
              automaticallyImplyLeading: false,
              foregroundColor: Colors.white,
              flexibleSpace: FlexibleSpaceBar(
                titlePadding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                title: const Text(
                  'Fix-rate board',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                  ),
                ),
                background: Stack(
                  fit: StackFit.expand,
                  children: [
                    const DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [AppTheme.seed, Color(0xFF14847E)],
                        ),
                      ),
                    ),
                    const Positioned(
                      left: 16,
                      bottom: 44,
                      right: 72,
                      child: Text(
                        'City-wide accessibility accountability',
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 11,
                          color: Color(0xD9FFFFFF),
                        ),
                      ),
                    ),
                    const Positioned(
                      right: 18,
                      top: 18,
                      child: Icon(Icons.bar_chart, size: 46, color: Colors.white70),
                    ),
                  ],
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 40),
              sliver: SliverList(
                delegate: SliverChildListDelegate([
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(Icons.verified, color: AppTheme.success),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  'Overall city fix rate',
                                  style: Theme.of(context).textTheme.titleMedium,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Semantics(
                            label: 'Overall city fix rate ${summary.fixRatePercent}%',
                            child: Text(
                              '${summary.fixRatePercent}%',
                              style: TextStyle(
                                fontSize: 42,
                                fontWeight: FontWeight.w900,
                                color: AppTheme.success,
                                height: 1,
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: LinearProgressIndicator(
                              value: (summary.fixRatePercent / 100).clamp(0.0, 1.0),
                              minHeight: 12,
                              backgroundColor: scheme.surfaceContainerHighest,
                              color: AppTheme.success,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            '${summary.fixedCount} of ${summary.totalReports} '
                            'reported barriers are verified fixed',
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  GridView.count(
                    crossAxisCount: 2,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    mainAxisSpacing: 10,
                    crossAxisSpacing: 10,
                    childAspectRatio: 1.65,
                    children: [
                      MetricCard(
                        label: 'Open barriers',
                        value: '${summary.openCount}',
                        icon: Icons.report_problem_outlined,
                        color: AppTheme.alert,
                      ),
                      MetricCard(
                        label: 'Wards tracked',
                        value: '${summary.wardStats.length}',
                        icon: Icons.location_city_outlined,
                        color: AppTheme.seed,
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Resolution by barrier category',
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          const SizedBox(height: 14),
                          FixRateBarChart(stats: summary.categoryStats),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Ward leaderboard',
                          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                fontWeight: FontWeight.w800,
                              ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    children: [
                      for (final option in FixRateSort.values)
                        ChoiceChip(
                          label: Text('Sort: ${option.label}'),
                          selected: controller.sort == option,
                          onSelected: (selected) {
                            if (selected) controller.setSort(option);
                          },
                        ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      _InfoChip(
                        icon: Icons.info_outline,
                        label: SeedData.dataSourceLabel,
                      ),
                      _InfoChip(
                        icon: Icons.cloud_off,
                        label: 'Not a live municipal feed',
                      ),
                    ],
                  ),
                ]),
              ),
            ),
            SliverList.separated(
              itemCount: sortedWards.length,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (context, index) => Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: WardRankTile(rank: index + 1, stats: sortedWards[index]),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _InfoChip extends StatelessWidget {
  const _InfoChip({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 360),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: scheme.primaryContainer,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 14, color: scheme.onPrimaryContainer),
            const SizedBox(width: 5),
            Flexible(
              child: Text(
                label,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: scheme.onPrimaryContainer,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
