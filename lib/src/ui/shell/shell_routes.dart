import 'package:custom_go_router/custom_go_router.dart';
import 'package:flutter/material.dart';

import '../app/app_dependencies.dart';
import '../jobs/controllers/jobs_controller.dart';
import '../jobs/controllers/jobs_store.dart';
import '../jobs/controllers/radar_status_controller.dart';
import '../jobs/controllers/radar_status_store.dart';
import '../settings/controllers/settings_controller.dart';
import '../settings/controllers/settings_store.dart';
import '../strategies/controllers/strategies_controller.dart';
import '../strategies/controllers/strategies_store.dart';
import '../tracked_jobs/controllers/tracked_jobs_controller.dart';
import '../tracked_jobs/controllers/tracked_jobs_store.dart';
import 'controller/shell_controller.dart';
import 'controller/shell_store.dart';
import 'controller/shell_tab_enum.dart';
import 'shell_page.dart';

class ShellRouteConfig extends AppRouteConfig {
  static const basePath = 'shell';

  @override
  final fullPath = '/$basePath';

  @override
  bool hasValidParams(Map<String, String> params, {Object? extra}) {
    return true;
  }

  @override
  AppRoute getRouteFromParams(Map<String, String> params) {
    final tab = ShellTabEnum.values.where((e) => e.name == params['tab']);

    return ShellRoute(tab: tab.isEmpty ? null : tab.first);
  }
}

class ShellRoute extends AppRoute {
  ShellRoute({this.tab});

  final ShellTabEnum? tab;

  late final store = ShellStore(initialTab: tab ?? ShellTabEnum.jobs);
  late final jobsStore = JobsStore();
  late final radarStatusStore = RadarStatusStore();
  late final strategiesStore = StrategiesStore();
  late final trackedJobsStore = TrackedJobsStore();
  late final settingsStore = SettingsStore();

  late final shellController = ShellController(
    appController: AppDependencies.get(),
    store: store,
    jobsController: JobsController(
      AppDependencies.get(),
      AppDependencies.get(),
      AppDependencies.get(),
      store: jobsStore,
      radarStatusController: RadarStatusController(
        AppDependencies.get(),
        AppDependencies.get(),
        store: radarStatusStore,
      ),
    ),
    trackedJobsController: TrackedJobsController(
      AppDependencies.get(),
      AppDependencies.get(),
      store: trackedJobsStore,
    ),
    strategiesController: StrategiesController(
      AppDependencies.get(),
      AppDependencies.get(),
      store: strategiesStore,
    ),
    settingsController: SettingsController(
      AppDependencies.get(),
      AppDependencies.get(),
      store: settingsStore,
    ),
  );

  @override
  String toPath() => Uri(
    path: '/${ShellRouteConfig.basePath}',
    queryParameters: tab == null ? null : {'tab': tab!.name},
  ).toString();

  @override
  Widget toScreen({Object? extra}) {
    return ShellPage(
      controller: shellController,
    );
  }
}
