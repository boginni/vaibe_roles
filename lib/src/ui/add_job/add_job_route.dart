import 'package:custom_go_router/custom_go_router.dart';
import 'package:flutter/material.dart';

import '../app/app_dependencies.dart';
import 'add_job_controller.dart';
import 'add_job_page.dart';
import 'add_job_store.dart';

class AddJobRouteConfig extends AppRouteConfig {
  static const basePath = 'add-job';

  @override
  final fullPath = '/$basePath';

  @override
  bool hasValidParams(Map<String, String> params, {Object? extra}) {
    return true;
  }

  @override
  AppRoute getRouteFromParams(Map<String, String> params) {
    return AddJobRoute();
  }
}

class AddJobRoute extends AppRoute {
  AddJobRoute();

  late final store = AddJobStore(today: DateUtils.dateOnly(DateTime.now()));

  @override
  String toPath() => Uri(path: '/${AddJobRouteConfig.basePath}').toString();

  @override
  Widget toScreen({Object? extra}) {
    return AddJobPage(
      controller: AddJobController(
        AppDependencies.get(),
        store: store,
      ),
    );
  }
}
