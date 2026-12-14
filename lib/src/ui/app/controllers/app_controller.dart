import 'package:feature_settings/feature_settings.dart';

import '../app_routes.dart';

class AppController {
  final Settings settings;
  final AppRoutes appRoutes;

  const AppController(
    this.settings, {
    required this.appRoutes,
  });

  Future<void> init() async {}

  Future<void> saveSettings() => settings.flush();
}
