import 'dart:async';

import '../../app/controllers/app_controller.dart';
import '../../jobs/controllers/jobs_controller.dart';
import '../../strategies/controllers/strategies_controller.dart';
import '../../tracked_jobs/controllers/tracked_jobs_controller.dart';
import 'shell_store.dart';

class ShellController {
  final ShellStore store;
  final AppController appController;
  final JobsController jobsController;
  final TrackedJobsController trackedJobsController;
  final StrategiesController strategiesController;

  const ShellController({
    required this.store,
    required this.appController,
    required this.jobsController,
    required this.trackedJobsController,
    required this.strategiesController,
  });

  void selectTab(ShellTabEnum tab) {
    store.state = ShellStoreState.ready(tab);

    switch (tab) {
      case ShellTabEnum.jobs:
        unawaited(jobsController.reloadTracking());
      case ShellTabEnum.tracked:
        unawaited(trackedJobsController.load());
      case ShellTabEnum.strategies:
        break;
    }
  }
}
