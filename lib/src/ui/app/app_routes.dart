import 'package:custom_go_router/custom_go_router.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../domain/repositories/auth_repository.dart';
import '../add_job/add_job_route.dart';
import '../auth/routes/auth_action_route.dart';
import '../auth/routes/email_verification_route.dart';
import '../auth/routes/one_time_code_route.dart';
import '../auth/routes/password_recovery_route.dart';
import '../auth/routes/password_reset_route.dart';
import '../auth/routes/sign_in_route.dart';
import '../auth/routes/sign_up_route.dart';
import '../profile/profile_route.dart';
import '../settings/settings_route.dart';
import '../shell/shell_route.dart';
import '../splash/splash_route.dart';

class AppRoutes {
  AppRoutes(this.authRepository);

  final AuthRepository authRepository;

  static final _signedOutPaths = {
    AuthActionRouteConfig().fullPath,
    EmailVerificationRouteConfig().fullPath,
    OneTimeCodeRouteConfig().fullPath,
    PasswordRecoveryRouteConfig().fullPath,
    PasswordResetRouteConfig().fullPath,
    SignInRouteConfig().fullPath,
    SignUpRouteConfig().fullPath,
  };

  GoRouter? _router;

  final navigatorKey = GlobalKey<NavigatorState>();

  GoRouter get routes {
    return _router ??= GoRouter(
      initialLocation: SplashRoute().toPath(),
      navigatorKey: navigatorKey,
      redirect: _requireSignIn,
      routes: [
        CustomGoRoute(
          config: SplashRouteConfig(),
        ),
        CustomGoRoute(
          config: ShellRouteConfig(),
        ),
        CustomGoRoute(
          config: AddJobRouteConfig(),
        ),
        CustomGoRoute(
          config: SettingsRouteConfig(),
        ),
        CustomGoRoute(
          config: ProfileRouteConfig(),
        ),
        CustomGoRoute(
          config: AuthActionRouteConfig(),
        ),
        CustomGoRoute(
          config: EmailVerificationRouteConfig(),
        ),
        CustomGoRoute(
          config: OneTimeCodeRouteConfig(),
        ),
        CustomGoRoute(
          config: PasswordRecoveryRouteConfig(),
        ),
        CustomGoRoute(
          config: PasswordResetRouteConfig(),
        ),
        CustomGoRoute(
          config: SignInRouteConfig(),
        ),
        CustomGoRoute(
          config: SignUpRouteConfig(),
        ),
      ],
    );
  }

  Future<String?> _requireSignIn(
    BuildContext context,
    GoRouterState state,
  ) async {
    if (_signedOutPaths.contains(state.uri.path)) {
      return null;
    }

    final userResult = await authRepository.currentUser();
    final isSignedOut = userResult.isSuccess && userResult.success == null;

    return isSignedOut ? SignInRoute().toPath() : null;
  }
}
