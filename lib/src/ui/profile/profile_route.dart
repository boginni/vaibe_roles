import 'package:custom_go_router/custom_go_router.dart';
import 'package:flutter/material.dart';

import '../app/app_dependencies.dart';
import 'controllers/profile_controller.dart';
import 'controllers/profile_store.dart';
import 'pages/profile_page.dart';

class ProfileRouteConfig extends AppRouteConfig {
  static const basePath = 'profile';

  @override
  final fullPath = '/$basePath';

  @override
  bool hasValidParams(Map<String, String> params, {Object? extra}) {
    return true;
  }

  @override
  AppRoute getRouteFromParams(Map<String, String> params) {
    return ProfileRoute();
  }
}

class ProfileRoute extends AppRoute {
  ProfileRoute();

  late final store = ProfileStore();

  @override
  String toPath() => '/${ProfileRouteConfig.basePath}';

  @override
  Widget toScreen({Object? extra}) {
    return ProfilePage(
      controller: ProfileController(
        AppDependencies.get(),
        store: store,
      ),
    );
  }
}
