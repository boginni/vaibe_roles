import 'package:custom_go_router/custom_go_router.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../add_job/add_job_route.dart';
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
}
