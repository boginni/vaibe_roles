import 'package:custom_go_router/custom_go_router.dart';
import 'package:feature_auth/feature_auth.dart';
import 'package:flutter/widgets.dart';

import '../../app/app_dependencies.dart';
import '../app_auth_settings.dart';

class PasswordRecoveryRouteConfig extends AppRouteConfig {
  static const basePath = 'password-recovery';

  @override
  final fullPath = '/$basePath';

  @override
  bool hasValidParams(Map<String, String> params, {Object? extra}) {
    return true;
  }

  @override
  AppRoute getRouteFromParams(Map<String, String> params) {
    return PasswordRecoveryRoute();
  }
}

class PasswordRecoveryRoute extends AppRoute {
  PasswordRecoveryRoute();

  late final store = PasswordRecoveryStore();

  @override
  String toPath() => Uri(
    path: '/${PasswordRecoveryRouteConfig.basePath}',
  ).toString();

  @override
  Widget toScreen({Object? extra}) {
    return PasswordRecoveryView(
      controller: PasswordRecoveryController(
        AppDependencies.get(),
        store: store,
      ),
      settings: const AppAuthSettings().view,
    );
  }
}
