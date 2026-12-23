import 'dart:convert';

import 'package:access_map/models/obstacle_report.dart';
import 'package:access_map/screens/report_form_screen.dart';
import 'package:access_map/services/location_service.dart';
import 'package:access_map/services/photo_service.dart';
import 'package:access_map/state/access_map_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker/image_picker.dart';

import 'test_helpers.dart';

const _tinyPngBase64 =
    'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mP8z8BQDwAEhQGAhKmMIQAAAABJRU5ErkJggg==';

class FakePhotoService extends PhotoService {
  FakePhotoService() : super(picker: ImagePicker());

  @override
  Future<PhotoResult?> pickFromGallery() async {
    return PhotoResult(
      bytes: base64Decode(_tinyPngBase64),
      name: 'barrier.png',
    );
  }
}

class FakeLocationService extends LocationService {
  const FakeLocationService();

  @override
  Future<LocationFix?> getCurrentPosition({
    Duration timeout = const Duration(seconds: 10),
  }) async {
    return const LocationFix(latitude: 28.6139, longitude: 77.2090, accuracy: 12);
  }
}

Future<AccessMapController> _createController() async {
  final controller = AccessMapController(
    repository: InMemoryRepository(),
    preferences: InMemoryPreferences(),
  );
  await controller.initialize();
  return controller;
}

Future<void> _pumpForm(WidgetTester tester, AccessMapController controller) async {
  setPhoneViewport(tester);
  await tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: ReportFormScreen(
          controller: controller,
          photoService: FakePhotoService(),
          locationService: const FakeLocationService(),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> _tapVisible(WidgetTester tester, Finder finder) async {
  await tester.scrollUntilVisible(
    finder,
    500,
    scrollable: find.byType(Scrollable).first,
  );
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Future<void> _enterVisible(
  WidgetTester tester,
  Finder finder,
  String text,
) async {
  await tester.scrollUntilVisible(
    finder,
    500,
    scrollable: find.byType(Scrollable).first,
  );
  await tester.pumpAndSettle();
  await tester.enterText(finder, text);
  await tester.pumpAndSettle();
}

Future<void> _fillValidForm(WidgetTester tester) async {
  await _enterVisible(
    tester,
    find.widgetWithText(TextFormField, 'Short title'),
    'Broken lift at station',
  );
  await _enterVisible(
    tester,
    find.widgetWithText(TextFormField, 'Describe the obstacle'),
    'The lift doors will not open on the platform level.',
  );
  await _enterVisible(
    tester,
    find.widgetWithText(TextFormField, 'Street / landmark'),
    'Central Station footbridge',
  );
  await _enterVisible(
    tester,
    find.widgetWithText(TextFormField, 'Latitude'),
    '28.6118',
  );
  await _enterVisible(
    tester,
    find.widgetWithText(TextFormField, 'Longitude'),
    '77.2133',
  );
}

void main() {
  testWidgets('validates required fields before saving', (tester) async {
    final controller = await _createController();
    final before = controller.reports.length;
    await _pumpForm(tester, controller);

    await _tapVisible(tester, find.text('Submit report to authority'));

    expect(find.text('Enter a title of at least 6 characters'), findsOneWidget);
    expect(
      find.text('Add at least 12 characters so the authority can act'),
      findsOneWidget,
    );
    expect(controller.reports, hasLength(before));
  });

  testWidgets('saves a report with photo, GPS and auto-assigned authority', (tester) async {
    final controller = await _createController();
    final before = controller.reports.length;
    await _pumpForm(tester, controller);

    await _tapVisible(tester, find.text('Lift'));
    await _tapVisible(tester, find.text('Choose photo'));
    await _tapVisible(tester, find.text('Use current GPS location'));
    await _fillValidForm(tester);

    expect(find.text('Public Lift Maintenance Unit'), findsWidgets);
    await _tapVisible(tester, find.text('Submit report to authority'));

    expect(controller.reports, hasLength(before + 1));
    final created = controller.reports.first;
    expect(created.isMine, isTrue);
    expect(created.category, ObstacleCategory.outOfOrderLift);
    expect(created.severity, ReportSeverity.high);
    expect(created.authorityId, 'auth-lifts');
    expect(created.status, ReportStatus.submitted);
    expect(created.photoDataBase64, isNotNull);
    expect(find.text('Report ${created.id}'), findsOneWidget);
  });

  testWidgets('queues offline and flushes via syncNow', (tester) async {
    final controller = await _createController();
    await controller.setOfflineMode(true);
    await _pumpForm(tester, controller);
    await _fillValidForm(tester);

    await _tapVisible(tester, find.text('Save to offline queue'));

    expect(controller.queuedReports, hasLength(1));
    final synced = await controller.syncNow();
    expect(synced, 1);
    expect(controller.queuedReports, isEmpty);
    expect(controller.reports.first.status, ReportStatus.submitted);
  });
}
