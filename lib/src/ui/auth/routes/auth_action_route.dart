import 'package:custom_go_router/custom_go_router.dart';
import 'package:flutter/widgets.dart';

import 'email_verification_route.dart';
import 'password_reset_route.dart';

/// The route for every emailed link: `mode` picks [EmailVerificationRoute].
///
/// QUIRK: Firebase sends every emailed link to one address, told apart by
/// `mode`, which also picks [PasswordResetRoute].
class AuthActionRouteConfig extends AppRouteConfig {
  static const basePath = 'auth-action';
  static const emailVerificationMode = 'verifyEmail';
  static const passwordResetMode = 'resetPassword';

  @override
  final fullPath = '/$basePath';

  @override
  bool hasValidParams(Map<String, String> params, {Object? extra}) {
    return params['oobCode']?.isNotEmpty ?? false;
  }

  @override
  AppRoute getRouteFromParams(Map<String, String> params) {
    return AuthActionRoute(
      isEmailVerification: params['mode'] == emailVerificationMode,
      code: params['oobCode'],
    );
  }
}

class AuthActionRoute extends AppRoute {
  AuthActionRoute({required this.isEmailVerification, required this.code});

  final bool isEmailVerification;
  final String? code;

  late final AppRoute page = isEmailVerification
      ? EmailVerificationRoute(code: code)
      : PasswordResetRoute(code: code);

  @override
  String toPath() => Uri(
    path: '/${AuthActionRouteConfig.basePath}',
    queryParameters: {
      'mode': isEmailVerification
          ? AuthActionRouteConfig.emailVerificationMode
          : AuthActionRouteConfig.passwordResetMode,
      'oobCode': ?code,
    },
  ).toString();

  @override
  Widget toScreen({Object? extra}) => page.toScreen();
}
