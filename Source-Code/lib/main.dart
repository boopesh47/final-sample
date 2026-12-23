import 'package:flutter/material.dart';

import 'app.dart';
import 'services/local_report_repository.dart';
import 'state/access_map_controller.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final preferences = await SharedPreferencesStore.create();
  final controller = AccessMapController(
    repository: LocalReportRepository(preferences: preferences),
    preferences: preferences,
  );
  await controller.initialize();
  runApp(AccessMapApp(controller: controller));
}
