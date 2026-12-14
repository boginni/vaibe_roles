import 'dart:async';

import '../../app/controllers/app_controller.dart';
import '../../jobs/controllers/jobs_controller.dart';
import '../../settings/controllers/settings_controller.dart';
import '../../strategies/controllers/strategies_controller.dart';
import '../../tracked_jobs/controllers/tracked_jobs_controller.dart';
import 'shell_store.dart';
import 'shell_tab_enum.dart';

class ShellController {
  final ShellStore store;
  final AppController appController;
  final JobsController jobsController;
  final TrackedJobsController trackedJobsController;
  final StrategiesController strategiesController;
  final SettingsController settingsController;

  const ShellController({
    required this.store,
    required this.appController,
    required this.jobsController,
    required this.trackedJobsController,
    required this.strategiesController,
    required this.settingsController,
  });

  void selectTab(ShellTabEnum tab) {
    store.tab = tab;

    switch (tab) {
      case ShellTabEnum.jobs:
        unawaited(jobsController.reloadTracking());
      case ShellTabEnum.tracked:
        unawaited(trackedJobsController.load());
      case ShellTabEnum.strategies:
        break;
      case ShellTabEnum.account:
        unawaited(settingsController.load());
    }
  }
}
