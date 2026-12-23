import 'package:flutter/material.dart';

import '../core/constants/seed_data.dart';
import '../core/theme/app_theme.dart';
import '../core/widgets/metric_card.dart';
import '../models/obstacle_report.dart';
import '../state/access_map_controller.dart';
import '../widgets/filter_bar.dart';
import '../widgets/report_card.dart';

/// Tab 1: public obstacle feed with KPI strip, search and filters.
class ReportsFeedScreen extends StatelessWidget {
  const ReportsFeedScreen({
    super.key,
    required this.controller,
    this.onReportTap,
    this.onGoToReportForm,
  });

  final AccessMapController controller;
  final void Function(ObstacleReport report)? onReportTap;
  final VoidCallback? onGoToReportForm;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        final summary = controller.fixRateSummary;
        final reports = controller.filteredReports;
        final scheme = Theme.of(context).colorScheme;

        return CustomScrollView(
          slivers: [
            SliverAppBar(
              expandedHeight: 130,
              pinned: true,
              automaticallyImplyLeading: false,
              foregroundColor: Colors.white,
              flexibleSpace: FlexibleSpaceBar(
                titlePadding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                title: const Text(
                  'AccessMap',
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
                          colors: [AppTheme.seed, Color(0xFF129292)],
                        ),
                      ),
                    ),
                    Positioned(
                      left: 16,
                      bottom: 48,
                      right: 72,
                      child: Text(
                        'Public accessibility barrier tracker',
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 11,
                          color: Colors.white.withValues(alpha: 0.9),
                        ),
                      ),
                    ),
                    const Positioned(
                      right: 14,
                      top: 12,
                      child: Image(
                        image: AssetImage('assets/images/logo.jpeg'),
                        width: 56,
                        height: 56,
                        fit: BoxFit.contain,
                        excludeFromSemantics: true,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 104),
              sliver: SliverList(
                delegate: SliverChildListDelegate([
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      _InfoChip(
                        icon: Icons.info_outline,
                        label: SeedData.dataSourceLabel,
                      ),
                      _InfoChip(
                        icon: Icons.no_crash_outlined,
                        label: 'Reports only - no route planning',
                      ),
                      if (controller.offlineMode)
                        _InfoChip(
                          icon: Icons.cloud_off,
                          label: 'Offline queue active',
                        ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  GridView.count(
                    crossAxisCount: 2,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    mainAxisSpacing: 10,
                    crossAxisSpacing: 10,
                    childAspectRatio: 1.55,
                    children: [
                      MetricCard(
                        label: 'Total reports',
                        value: '${summary.totalReports}',
                        icon: Icons.assignment_outlined,
                        color: AppTheme.seed,
                      ),
                      MetricCard(
                        label: 'Fixed',
                        value: '${summary.fixedCount}',
                        icon: Icons.verified,
                        color: AppTheme.success,
                      ),
                      MetricCard(
                        label: 'City fix rate',
                        value: '${summary.fixRatePercent}%',
                        icon: Icons.trending_up,
                        color: AppTheme.success,
                        caption: '${summary.openCount} still open',
                      ),
                      MetricCard(
                        label: 'Warnings logged',
                        value: '${reports.fold<int>(0, (sum, r) => sum + r.confirmations)}',
                        icon: Icons.thumb_up_alt_outlined,
                        color: AppTheme.warning,
                        caption: '"Still blocked" votes',
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  FilterBar(controller: controller),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Showing ${reports.length} of ${controller.reports.length} reports',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                      TextButton.icon(
                        onPressed: onGoToReportForm,
                        icon: const Icon(Icons.add, size: 16),
                        label: const Text('New report'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                ]),
              ),
            ),
            if (reports.isEmpty)
              SliverFillRemaining(
                hasScrollBody: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(24, 12, 24, 110),
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.search_off, size: 48, color: scheme.primary),
                        const SizedBox(height: 12),
                        const Text(
                          'No barriers match these filters',
                          textAlign: TextAlign.center,
                          style: TextStyle(fontWeight: FontWeight.w700),
                        ),
                        const SizedBox(height: 8),
                        TextButton(
                          onPressed: controller.clearFilters,
                          child: const Text('Clear filters'),
                        ),
                      ],
                    ),
                  ),
                ),
              )
            else
              SliverList.separated(
                itemCount: reports.length,
                separatorBuilder: (_, __) => const SizedBox(height: 10),
                itemBuilder: (context, index) {
                  final report = reports[index];
                  return ReportCard(
                    report: report,
                    authorityName: controller.authorityFor(report).name,
                    onTap: onReportTap == null ? null : () => onReportTap!(report),
                  );
                },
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
    return Semantics(
      label: label,
      child: Container(
        constraints: const BoxConstraints(maxWidth: 360),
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
