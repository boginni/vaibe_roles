import 'package:feature_settings/feature_settings.dart';
import 'package:flutter/material.dart';

import 'src/ui/app/app_dependencies.dart';
import 'src/ui/app/app_routes.dart';
import 'src/ui/app/app_widget.dart';
import 'src/ui/app/controllers/app_controller.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  AppDependencies.init();

  final settings = AppDependencies.get<Settings>();
  final loadResult = await settings.load();

  settings.failures.listen((failure) => failure.throwError());

  final controller = AppController(
    settings,
    appRoutes: AppRoutes(AppDependencies.get()),
  );

  AppDependencies.registerSingleton(controller);

  runApp(AppWidget(controller: controller));

  if (loadResult.isFailure) {
    loadResult.failure.throwError();
  }
}
