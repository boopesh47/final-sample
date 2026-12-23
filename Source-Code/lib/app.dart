import 'package:flutter/material.dart';

import 'core/theme/app_theme.dart';
import 'models/obstacle_report.dart';
import 'screens/activity_screen.dart';
import 'screens/fix_rate_board_screen.dart';
import 'screens/report_detail_screen.dart';
import 'screens/report_form_screen.dart';
import 'screens/reports_feed_screen.dart';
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
          home: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 720),
              child: AccessMapShell(controller: controller),
            ),
          ),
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

  void _selectTab(int index) => setState(() => _selectedIndex = index);

  void _openReport(ObstacleReport report) {
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: ReportDetailScreen(
              controller: widget.controller,
              reportId: report.id,
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      body: SafeArea(
        child: IndexedStack(
          index: _selectedIndex,
          children: [
            ReportsFeedScreen(
              controller: widget.controller,
              onGoToReportForm: () => _selectTab(1),
              onReportTap: _openReport,
            ),
            ReportFormScreen(controller: widget.controller),
            FixRateBoardScreen(controller: widget.controller),
            ActivityScreen(
              controller: widget.controller,
              onReportTap: _openReport,
            ),
          ],
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: _selectTab,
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
              onPressed: () => _selectTab(1),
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
