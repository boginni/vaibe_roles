import 'package:custom_go_router/custom_go_router.dart';
import 'package:feature_auth/feature_auth.dart';
import 'package:flutter/widgets.dart';

import '../../app/app_dependencies.dart';
import '../app_auth_settings.dart';

class SignInRouteConfig extends AppRouteConfig {
  static const basePath = 'sign-in';

  @override
  final fullPath = '/$basePath';

  @override
  bool hasValidParams(Map<String, String> params, {Object? extra}) {
    return true;
  }

  @override
  AppRoute getRouteFromParams(Map<String, String> params) {
    return SignInRoute();
  }
}

class SignInRoute extends AppRoute {
  SignInRoute();

  late final store = SignInStore();

  @override
  String toPath() => Uri(
    path: '/${SignInRouteConfig.basePath}',
  ).toString();

  @override
  Widget toScreen({Object? extra}) {
    return SignInView(
      controller: SignInController(
        AppDependencies.get(),
        store: store,
        destinationSettings: const AppAuthSettings().destinationSettings,
      ),
      settings: const AppAuthSettings().view,
    );
  }
}
