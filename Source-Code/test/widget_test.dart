import 'package:access_map/app.dart';
import 'package:access_map/models/obstacle_report.dart';
import 'package:access_map/state/access_map_controller.dart';
import 'package:access_map/widgets/report_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'test_helpers.dart';

Future<AccessMapController> _createController() async {
  final preferences = InMemoryPreferences();
  final controller = AccessMapController(
    repository: InMemoryRepository(),
    preferences: preferences,
  );
  await controller.initialize();
  return controller;
}

Future<void> _pumpFeed(WidgetTester tester, AccessMapController controller) async {
  setPhoneViewport(tester);
  await tester.pumpWidget(AccessMapApp(controller: controller));
  await tester.pumpAndSettle();
}

void main() {
  test('formatRelativeTime produces readable labels', () {
    final now = DateTime(2026, 12, 23, 12);
    expect(formatRelativeTime(now, now), 'Just now');
    expect(formatRelativeTime(now.subtract(const Duration(minutes: 25)), now), '25m ago');
    expect(formatRelativeTime(now.subtract(const Duration(hours: 5)), now), '5h ago');
    expect(formatRelativeTime(now.subtract(const Duration(days: 3)), now), '3d ago');
  });

  testWidgets('shows the four-tab shell and public reports feed', (tester) async {
    final controller = await _createController();
    await _pumpFeed(tester, controller);

    expect(find.text('AccessMap'), findsOneWidget);
    expect(find.text('Public accessibility barrier tracker'), findsOneWidget);
    expect(find.text('Sample city data'), findsOneWidget);
    expect(find.text('Total reports'), findsOneWidget);
    expect(find.text('City fix rate'), findsOneWidget);
    await tester.scrollUntilVisible(
      firstOrNone(find.byType(ReportCard)),
      400,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.byType(ReportCard), findsWidgets);
    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.byType(NavigationDestination), findsNWidgets(4));
  });

  testWidgets('search narrows the public report feed', (tester) async {
    final controller = await _createController();
    await _pumpFeed(tester, controller);

    await tester.ensureVisible(find.byType(TextField).first);
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, 'Collapsed kerb ramp');
    await tester.pumpAndSettle();

    expect(find.text('Collapsed kerb ramp at Civic Square'), findsOneWidget);
    expect(find.text('Station footbridge lift out of service'), findsNothing);
    expect(controller.filteredReports, hasLength(1));
  });

  testWidgets('category filter narrows the public report feed', (tester) async {
    final controller = await _createController();
    await _pumpFeed(tester, controller);

    await tester.scrollUntilVisible(
      find.text('Lift'),
      400,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Lift'));
    await tester.pumpAndSettle();

    expect(controller.categoryFilter, ObstacleCategory.outOfOrderLift);
    expect(
      controller.filteredReports.every(
        (r) => r.category == ObstacleCategory.outOfOrderLift,
      ),
      isTrue,
    );
    expect(find.text('Collapsed kerb ramp at Civic Square'), findsNothing);
  });

  testWidgets('bottom navigation switches away from and back to Reports', (tester) async {
    final controller = await _createController();
    await _pumpFeed(tester, controller);

    expect(find.text('AccessMap'), findsOneWidget);
    await tester.tap(find.text('Board'));
    await tester.pumpAndSettle();
    expect(find.text('AccessMap'), findsNothing);
    await tester.tap(find.text('Reports'));
    await tester.pumpAndSettle();
    expect(find.text('AccessMap'), findsOneWidget);
  });
}
