import 'package:custom_go_router/custom_go_router.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../domain/repositories/auth_repository.dart';
import '../add_job/add_job_route.dart';
import '../app/app_dependencies.dart';
import '../shell/shell_routes.dart';
import '../sign_in/sign_in_route.dart';
import '../splash/splash_route.dart';

class AppRoutes {
  AppRoutes();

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
          config: SignInRouteConfig(),
        ),
      ],
    );
  }

  Future<String?> _requireSignIn(
    BuildContext context,
    GoRouterState state,
  ) async {
    final signIn = SignInRoute().toPath();

    if (state.uri.path == Uri.parse(signIn).path) {
      return null;
    }

    final user = await AppDependencies.get<AuthRepository>().currentUser();

    return user.isSuccess && user.success == null ? signIn : null;
  }
}
