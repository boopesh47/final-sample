import 'package:flutter/material.dart';

import 'core/constants/seed_data.dart';
import 'core/theme/app_theme.dart';
import 'core/widgets/category_icon.dart';
import 'core/widgets/metric_card.dart';
import 'core/widgets/status_badge.dart';
import 'state/access_map_controller.dart';

/// Root widget for AccessMap: Material 3 themes and the four-tab navigation shell.
class AccessMapApp extends StatelessWidget {
  const AccessMapApp({super.key, required this.controller});

  final AccessMapController controller;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        return MaterialApp(
          title: 'AccessMap',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light,
          darkTheme: AppTheme.dark,
          themeMode: controller.themeMode,
          home: AccessMapShell(controller: controller),
        );
      },
    );
  }
}

/// Bottom navigation shell with four destinations.
class AccessMapShell extends StatefulWidget {
  const AccessMapShell({super.key, required this.controller});

  final AccessMapController controller;

  @override
  State<AccessMapShell> createState() => _AccessMapShellState();
}

class _AccessMapShellState extends State<AccessMapShell> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      body: SafeArea(
        child: IndexedStack(
          index: _selectedIndex,
          children: [
            _ShellOverview(controller: widget.controller),
            const _PlaceholderTab(title: 'Report', icon: Icons.add_a_photo_outlined),
            const _PlaceholderTab(title: 'Board', icon: Icons.bar_chart),
            const _PlaceholderTab(title: 'Activity', icon: Icons.history),
          ],
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) => setState(() => _selectedIndex = index),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.list_alt_outlined),
            selectedIcon: Icon(Icons.list_alt),
            label: 'Reports',
          ),
          NavigationDestination(
            icon: Icon(Icons.add_a_photo_outlined),
            selectedIcon: Icon(Icons.add_a_photo),
            label: 'Report',
          ),
          NavigationDestination(
            icon: Icon(Icons.bar_chart_outlined),
            selectedIcon: Icon(Icons.bar_chart),
            label: 'Board',
          ),
          NavigationDestination(
            icon: Icon(Icons.history_outlined),
            selectedIcon: Icon(Icons.history),
            label: 'Activity',
          ),
        ],
      ),
      floatingActionButton: _selectedIndex == 0
          ? FloatingActionButton.extended(
              onPressed: () => setState(() => _selectedIndex = 1),
              icon: const Icon(Icons.add),
              label: const Text('Report a barrier'),
              tooltip: 'Create a new accessibility obstacle report',
            )
          : null,
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      backgroundColor: scheme.surface,
    );
  }
}

/// M1 shell overview demonstrating seeded data, themes and shared widgets.
class _ShellOverview extends StatelessWidget {
  const _ShellOverview({required this.controller});

  final AccessMapController controller;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        final summary = controller.fixRateSummary;
        final reports = controller.filteredReports;
        return CustomScrollView(
          slivers: [
            SliverAppBar(
              expandedHeight: 110,
              floating: false,
              pinned: false,
              flexibleSpace: FlexibleSpaceBar(
                title: const Text('AccessMap'),
                titlePadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                background: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        AppTheme.seed,
                        AppTheme.seed.withValues(alpha: 0.65),
                      ],
                    ),
                  ),
                  child: const Align(
                    alignment: Alignment.topRight,
                    child: Padding(
                      padding: EdgeInsets.all(16),
                      child: Icon(Icons.accessible, size: 44, color: Colors.white70),
                    ),
                  ),
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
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
                        label: 'No route planning',
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  GridView.count(
                    crossAxisCount: 2,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    mainAxisSpacing: 10,
                    crossAxisSpacing: 10,
                    childAspectRatio: 1.5,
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
                      ),
                      MetricCard(
                        label: 'Still open',
                        value: '${summary.openCount}',
                        icon: Icons.report_problem_outlined,
                        color: AppTheme.alert,
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Text(
                    'Recent public barrier reports',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 10),
                  ...reports.take(5).map((report) {
                    final authority = controller.authorityFor(report);
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Card(
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              CategoryIcon(category: report.category),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      report.title,
                                      style: const TextStyle(
                                          fontWeight: FontWeight.w700),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      '${report.ward} - ${authority.name}',
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodySmall,
                                    ),
                                    const SizedBox(height: 8),
                                    StatusBadge(status: report.status, compact: true),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  }),
                ]),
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
    return Container(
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
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: scheme.onPrimaryContainer,
            ),
          ),
        ],
      ),
    );
  }
}

class _PlaceholderTab extends StatelessWidget {
  const _PlaceholderTab({required this.title, required this.icon});

  final String title;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 48, color: Theme.of(context).colorScheme.primary),
          const SizedBox(height: 12),
          Text(
            '$title screen',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 6),
          Text(
            'Implemented in the next milestone',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ],
      ),
    );
  }
}
