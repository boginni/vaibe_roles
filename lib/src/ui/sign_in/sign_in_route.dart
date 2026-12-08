import 'package:custom_go_router/custom_go_router.dart';
import 'package:flutter/material.dart';

import '../app/app_dependencies.dart';
import 'sign_in_controller.dart';
import 'sign_in_mode_enum.dart';
import 'sign_in_page.dart';
import 'sign_in_store.dart';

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
    return SignInRoute(upgradeGuest: params['upgrade'] == 'true');
  }
}

class SignInRoute extends AppRoute {
  SignInRoute({this.upgradeGuest = false});

  final bool upgradeGuest;

  late final store = SignInStore(
    mode: upgradeGuest ? SignInModeEnum.upgradeGuest : SignInModeEnum.signIn,
  );

  @override
  String toPath() => Uri(
    path: '/${SignInRouteConfig.basePath}',
    queryParameters: upgradeGuest ? {'upgrade': 'true'} : null,
  ).toString();

  @override
  Widget toScreen({Object? extra}) {
    return SignInPage(
      controller: SignInController(
        AppDependencies.get(),
        store: store,
      ),
    );
  }
}
