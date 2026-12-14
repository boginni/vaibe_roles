import 'package:custom_go_router/custom_go_router.dart';
import 'package:flutter/material.dart';

import '../app/app_dependencies.dart';
import 'controllers/settings_controller.dart';
import 'controllers/settings_store.dart';
import 'pages/settings_page.dart';

class SettingsRouteConfig extends AppRouteConfig {
  static const basePath = 'settings';

  @override
  final fullPath = '/$basePath';

  @override
  bool hasValidParams(Map<String, String> params, {Object? extra}) {
    return true;
  }

  @override
  AppRoute getRouteFromParams(Map<String, String> params) {
    return SettingsRoute();
  }
}

class SettingsRoute extends AppRoute {
  SettingsRoute();

  late final store = SettingsStore();

  @override
  String toPath() => '/${SettingsRouteConfig.basePath}';

  @override
  Widget toScreen({Object? extra}) {
    return SettingsPage(
      controller: SettingsController(
        AppDependencies.get(),
        AppDependencies.get(),
        store: store,
      ),
    );
  }
}
