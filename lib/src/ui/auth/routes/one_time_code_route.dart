import 'package:custom_go_router/custom_go_router.dart';
import 'package:feature_auth/feature_auth.dart';
import 'package:flutter/widgets.dart';

import '../../app/app_dependencies.dart';
import '../app_auth_settings.dart';

class OneTimeCodeRouteConfig extends AppRouteConfig {
  static const basePath = 'one-time-code';

  @override
  final fullPath = '/$basePath';

  @override
  bool hasValidParams(Map<String, String> params, {Object? extra}) {
    return true;
  }

  @override
  AppRoute getRouteFromParams(Map<String, String> params) {
    return OneTimeCodeRoute();
  }
}

class OneTimeCodeRoute extends AppRoute {
  OneTimeCodeRoute();

  late final store = OneTimeCodeStore();

  @override
  String toPath() => Uri(
    path: '/${OneTimeCodeRouteConfig.basePath}',
  ).toString();

  @override
  Widget toScreen({Object? extra}) {
    return OneTimeCodeView(
      controller: OneTimeCodeController(
        AppDependencies.get(),
        store: store,
        destinationSettings: const AppAuthSettings().destinationSettings,
      ),
      settings: const AppAuthSettings().view,
    );
  }
}
