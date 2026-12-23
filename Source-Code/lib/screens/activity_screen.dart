import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';
import '../models/obstacle_report.dart';
import '../state/access_map_controller.dart';
import '../widgets/report_card.dart';

/// Tab 4: device-local reports, offline outbox, theme and sample-data controls.
class ActivityScreen extends StatelessWidget {
  const ActivityScreen({
    super.key,
    required this.controller,
    this.onReportTap,
  });

  final AccessMapController controller;
  final void Function(ObstacleReport report)? onReportTap;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        final mine = controller.myReports;
        final queued = controller.queuedReports;
        final scheme = Theme.of(context).colorScheme;

        return CustomScrollView(
          slivers: [
            SliverAppBar(
              expandedHeight: 122,
              pinned: true,
              automaticallyImplyLeading: false,
              foregroundColor: Colors.white,
              flexibleSpace: FlexibleSpaceBar(
                titlePadding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                title: const Text(
                  'Activity & settings',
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
                          colors: [AppTheme.seed, Color(0xFF107C78)],
                        ),
                      ),
                    ),
                    const Positioned(
                      left: 16,
                      bottom: 44,
                      right: 72,
                      child: Text(
                        'This device only',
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
                      child: Icon(Icons.history, size: 46, color: Colors.white70),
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
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(Icons.cloud_off, color: AppTheme.warning),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  'Offline outbox',
                                  style: Theme.of(context).textTheme.titleMedium,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            queued.isEmpty
                                ? 'No reports waiting to sync.'
                                : '${queued.length} report${queued.length == 1 ? '' : 's'} '
                                    'waiting to sync to the responsible authority.',
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                          const SizedBox(height: 10),
                          Row(
                            children: [
                              Expanded(
                                child: FilledButton.icon(
                                  onPressed: queued.isEmpty
                                      ? null
                                      : () async {
                                          final count = await controller.syncNow();
                                          if (context.mounted) {
                                            ScaffoldMessenger.of(context)
                                                .showSnackBar(
                                              SnackBar(
                                                content: Text(
                                                  count == 1
                                                      ? '1 queued report synced'
                                                      : '$count queued reports synced',
                                                ),
                                              ),
                                            );
                                          }
                                        },
                                  icon: const Icon(Icons.sync),
                                  label: const Text('Sync Now'),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          SwitchListTile(
                            contentPadding: EdgeInsets.zero,
                            title: const Text('Simulate offline mode'),
                            subtitle: const Text(
                              'New reports are queued locally until synced.',
                            ),
                            value: controller.offlineMode,
                            onChanged: controller.setOfflineMode,
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(Icons.brightness_6_outlined,
                                  color: scheme.primary),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  'Appearance',
                                  style: Theme.of(context).textTheme.titleMedium,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Wrap(
                            spacing: 8,
                            children: [
                              for (final entry in const {
                                ThemeMode.system: 'System',
                                ThemeMode.light: 'Light',
                                ThemeMode.dark: 'Dark',
                              }.entries)
                                ChoiceChip(
                                  label: Text(entry.value),
                                  selected: controller.themeMode == entry.key,
                                  onSelected: (selected) {
                                    if (selected) {
                                      controller.setThemeMode(entry.key);
                                    }
                                  },
                                ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'My reports (${mine.length})',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                  ),
                  const SizedBox(height: 8),
                  if (mine.isEmpty)
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(18),
                        child: Column(
                          children: [
                            Icon(Icons.assignment_outlined,
                                size: 38, color: scheme.primary),
                            const SizedBox(height: 10),
                            const Text(
                              'No reports submitted from this device yet',
                              textAlign: TextAlign.center,
                              style: TextStyle(fontWeight: FontWeight.w700),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              'Use the Report tab to photograph and submit a '
                              'barrier. Your reports will appear here for tracking.',
                              textAlign: TextAlign.center,
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                    )
                  else
                    Column(
                      children: [
                        for (final report in mine) ...[
                          ReportCard(
                            report: report,
                            authorityName:
                                controller.authorityFor(report).name,
                            onTap: onReportTap == null
                                ? null
                                : () => onReportTap!(report),
                          ),
                          const SizedBox(height: 10),
                        ],
                      ],
                    ),
                  const SizedBox(height: 12),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Local data',
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'Reports, photos and settings are stored only on '
                            'this device. Authority dispatch and status updates '
                            'are simulated; no live municipal API is connected.',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                          const SizedBox(height: 10),
                          OutlinedButton.icon(
                            onPressed: () async {
                              final confirmed = await showDialog<bool>(
                                context: context,
                                builder: (dialogContext) => AlertDialog(
                                  title: const Text('Reset sample data?'),
                                  content: const Text(
                                    'This clears reports saved on this device '
                                    'and restores the sample city dataset.',
                                  ),
                                  actions: [
                                    TextButton(
                                      onPressed: () =>
                                          Navigator.of(dialogContext).pop(false),
                                      child: const Text('Cancel'),
                                    ),
                                    FilledButton(
                                      onPressed: () =>
                                          Navigator.of(dialogContext).pop(true),
                                      child: const Text('Reset'),
                                    ),
                                  ],
                                ),
                              );
                              if (confirmed == true) {
                                await controller.resetSampleData();
                                if (context.mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text('Sample city data restored'),
                                    ),
                                  );
                                }
                              }
                            },
                            icon: const Icon(Icons.restore),
                            label: const Text('Reset sample data'),
                          ),
                        ],
                      ),
                    ),
                  ),
                ]),
              ),
            ),
          ],
        );
      },
    );
  }
}
