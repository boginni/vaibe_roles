import 'package:custom_go_router/custom_go_router.dart';
import 'package:feature_auth/feature_auth.dart';
import 'package:flutter/widgets.dart';

import '../../app/app_dependencies.dart';
import '../app_auth_settings.dart';

class SignUpRouteConfig extends AppRouteConfig {
  static const basePath = 'sign-up';

  @override
  final fullPath = '/$basePath';

  @override
  bool hasValidParams(Map<String, String> params, {Object? extra}) {
    return true;
  }

  @override
  AppRoute getRouteFromParams(Map<String, String> params) {
    return SignUpRoute(isUpgradingGuest: params['upgrade'] == 'true');
  }
}

class SignUpRoute extends AppRoute {
  SignUpRoute({this.isUpgradingGuest = false});

  final bool isUpgradingGuest;

  late final store = SignUpStore();

  @override
  String toPath() => Uri(
    path: '/${SignUpRouteConfig.basePath}',
    queryParameters: isUpgradingGuest ? {'upgrade': 'true'} : null,
  ).toString();

  @override
  Widget toScreen({Object? extra}) {
    return SignUpView(
      controller: SignUpController(
        AppDependencies.get(),
        store: store,
        isUpgradingGuest: isUpgradingGuest,
        destinationSettings: const AppAuthSettings().destinationSettings,
      ),
      settings: const AppAuthSettings().view,
    );
  }
}
