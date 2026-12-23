import 'package:access_map/app.dart';
import 'package:access_map/models/obstacle_report.dart';
import 'package:access_map/state/access_map_controller.dart';
import 'package:access_map/widgets/report_card.dart';
import 'package:access_map/widgets/status_timeline.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'test_helpers.dart';

Future<AccessMapController> _createController() async {
  final controller = AccessMapController(
    repository: InMemoryRepository(),
    preferences: InMemoryPreferences(),
  );
  await controller.initialize();
  return controller;
}

Future<void> _scrollTo(WidgetTester tester, Finder finder) async {
  for (var i = 0; i < 20 && finder.evaluate().isEmpty; i++) {
    await tester.drag(find.byType(Scrollable).first, const Offset(0, -350));
    await tester.pumpAndSettle();
  }
  if (finder.evaluate().isNotEmpty) {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
  }
}

Future<AccessMapController> _openFirstReport(WidgetTester tester) async {
  final controller = await _createController();
  setPhoneViewport(tester);
  await tester.pumpWidget(AccessMapApp(controller: controller));
  await tester.pumpAndSettle();
  await tester.scrollUntilVisible(
    firstOrNone(find.byType(ReportCard)),
    400,
    scrollable: find.byType(Scrollable).first,
  );
  await tester.tap(find.byType(ReportCard).first);
  await tester.pumpAndSettle();
  return controller;
}

void main() {
  testWidgets('opens report detail with location, authority and timeline', (tester) async {
    final controller = await _openFirstReport(tester);
    final target = controller.filteredReports.first;

    expect(find.text('Report ${target.id}'), findsOneWidget);
    expect(find.text('Barrier location'), findsWidgets);
    expect(find.text('Responsible authority'), findsWidgets);
    await _scrollTo(tester, find.text('Public status timeline'));
    expect(find.text('Public status timeline'), findsOneWidget);
    expect(find.byType(StatusTimeline), findsOneWidget);
    await _scrollTo(tester, find.text('Verified fixed'));
    expect(find.text('Still blocked'), findsOneWidget);
    expect(find.text('Verified fixed'), findsOneWidget);
  });

  testWidgets('Still blocked confirmation increments the counter', (tester) async {
    final controller = await _openFirstReport(tester);
    final target = controller.filteredReports.first;
    final before = target.confirmations;

    await _scrollTo(tester, find.text('Still blocked'));
    await tester.tap(find.text('Still blocked'));
    await tester.pumpAndSettle();

    expect(controller.reportById(target.id)?.confirmations, before + 1);
  });

  testWidgets('simulated authority status update appends a timeline event', (tester) async {
    final controller = await _openFirstReport(tester);
    final target = controller.filteredReports.first;
    final initialEvents = target.timeline.length;

    final button = find.widgetWithText(OutlinedButton, 'In progress');
    await _scrollTo(tester, button);
    await tester.tap(button);
    await tester.pumpAndSettle();

    final updated = controller.reportById(target.id);
    expect(updated?.status, ReportStatus.inProgress);
    expect(updated?.timeline.length, greaterThan(initialEvents));
  });
}
