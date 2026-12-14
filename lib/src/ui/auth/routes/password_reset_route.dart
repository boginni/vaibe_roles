import 'package:custom_go_router/custom_go_router.dart';
import 'package:feature_auth/feature_auth.dart';
import 'package:flutter/widgets.dart';

import '../../app/app_dependencies.dart';
import '../app_auth_settings.dart';

class PasswordResetRouteConfig extends AppRouteConfig {
  static const basePath = 'password-reset';

  @override
  final fullPath = '/$basePath';

  @override
  bool hasValidParams(Map<String, String> params, {Object? extra}) {
    return params['code']?.isNotEmpty ?? false;
  }

  @override
  AppRoute getRouteFromParams(Map<String, String> params) {
    return PasswordResetRoute(code: params['code']);
  }
}

class PasswordResetRoute extends AppRoute {
  PasswordResetRoute({this.code});

  final String? code;

  late final store = PasswordResetStore();

  @override
  String toPath() => Uri(
    path: '/${PasswordResetRouteConfig.basePath}',
    queryParameters: code == null ? null : {'code': code},
  ).toString();

  @override
  Widget toScreen({Object? extra}) {
    return PasswordResetView(
      controller: PasswordResetController(
        AppDependencies.get(),
        store: store,
        code: code,
      ),
      settings: const AppAuthSettings().view,
    );
  }
}
