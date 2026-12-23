import 'package:access_map/app.dart';
import 'package:access_map/models/obstacle_report.dart';
import 'package:access_map/state/access_map_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'test_helpers.dart';

Future<AccessMapController> _pumpApp(WidgetTester tester) async {
  final controller = AccessMapController(
    repository: InMemoryRepository(),
    preferences: InMemoryPreferences(),
  );
  await controller.initialize();
  setPhoneViewport(tester);
  await tester.pumpWidget(AccessMapApp(controller: controller));
  await tester.pumpAndSettle();
  await tester.tap(find.text('Activity'));
  await tester.pumpAndSettle();
  return controller;
}

Future<void> _scrollTo(WidgetTester tester, Finder finder) async {
  await tester.scrollUntilVisible(
    finder,
    500,
    scrollable: find.byType(Scrollable).first,
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('shows outbox, appearance and my-reports sections', (tester) async {
    await _pumpApp(tester);
    expect(find.text('Activity & settings'), findsOneWidget);
    expect(find.text('Offline outbox'), findsOneWidget);
    await _scrollTo(tester, find.text('Appearance'));
    expect(find.text('Appearance'), findsOneWidget);
    await _scrollTo(tester, find.text('My reports (0)'));
    expect(find.text('My reports (0)'), findsOneWidget);
    await _scrollTo(tester, find.text('Reset sample data'));
    expect(find.text('Reset sample data'), findsOneWidget);
  });

  testWidgets('switches theme mode', (tester) async {
    final controller = await _pumpApp(tester);
    expect(controller.themeMode, ThemeMode.system);
    await _scrollTo(tester, find.text('Dark'));
    await tester.tap(find.text('Dark'));
    await tester.pumpAndSettle();
    expect(controller.themeMode, ThemeMode.dark);
    await tester.tap(find.text('Light'));
    await tester.pumpAndSettle();
    expect(controller.themeMode, ThemeMode.light);
  });

  testWidgets('toggles offline mode and syncs a queued report', (tester) async {
    final controller = await _pumpApp(tester);
    await _scrollTo(tester, find.byType(SwitchListTile));
    await tester.tap(find.byType(SwitchListTile));
    await tester.pumpAndSettle();
    expect(controller.offlineMode, isTrue);

    await controller.submitReport(
      category: ObstacleCategory.blockedFootpath,
      title: 'Blocking crates on pavement',
      description: 'Crates completely block the accessible footpath.',
      severity: ReportSeverity.high,
      ward: 'Central Ward',
      address: 'Market Lane',
      latitude: 28.61,
      longitude: 77.21,
    );
    await tester.pumpAndSettle();
    expect(controller.queuedReports, hasLength(1));
    await _scrollTo(tester, find.text('My reports (1)'));
    expect(find.text('My reports (1)'), findsOneWidget);

    await _scrollTo(tester, find.text('Sync Now'));
    await tester.tap(find.text('Sync Now'));
    await tester.pumpAndSettle();
    expect(controller.queuedReports, isEmpty);
    expect(controller.myReports.first.status, ReportStatus.submitted);
  });

  testWidgets('resets sample data after confirmation', (tester) async {
    final controller = await _pumpApp(tester);
    await controller.submitReport(
      category: ObstacleCategory.brokenRamp,
      title: 'Damaged approach ramp',
      description: 'The ramp slab is cracked and uneven.',
      severity: ReportSeverity.medium,
      ward: 'Northside Ward',
      address: 'Park Gate',
      latitude: 28.63,
      longitude: 77.19,
    );
    await tester.pumpAndSettle();
    expect(controller.myReports, hasLength(1));

    await _scrollTo(tester, find.text('Reset sample data'));
    await tester.tap(find.text('Reset sample data'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Reset'));
    await tester.pumpAndSettle();

    expect(controller.myReports, isEmpty);
    expect(controller.reports.every((r) => !r.isMine), isTrue);
  });
}
