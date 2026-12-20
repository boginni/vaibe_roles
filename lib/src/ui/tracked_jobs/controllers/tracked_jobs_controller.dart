import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../../../domain/dto/entities/tracked_job_entity.dart';
import '../../../domain/repositories/device_runtime_repository.dart';
import '../../../domain/repositories/job_tracking_repository.dart';
import 'tracked_jobs_store.dart';
import 'tracked_jobs_tab_enum.dart';

class TrackedJobsController {
  final JobTrackingRepository trackingRepository;
  final DeviceRuntimeRepository runtimeRepository;
  final TrackedJobsStore store;

  const TrackedJobsController(
    this.trackingRepository,
    this.runtimeRepository, {
    required this.store,
  });

  Future<void> load() async {
    if (store.state is! TrackedJobsStoreSuccessState) {
      store.state = TrackedJobsStoreState.loading();
    }

    final result = await trackingRepository.getTrackedJobs();

    if (result.isFailure) {
      store.state = TrackedJobsStoreState.failure(result.failure);
      result.failure.throwError();
    }

    store.state = TrackedJobsStoreState.success(result.success);
  }

  void selectTab(TrackedJobsTabEnum tab) {
    store.tab = tab;
  }

  Future<void> onJobAdded(TrackedJobsTabEnum tab) async {
    selectTab(tab);
    await load();
  }

  Future<Result<void>> openJob(TrackedJobEntity tracked) async {
    if (tracked.job.url.isEmpty) {
      return const Result.success();
    }

    final openResult = await runtimeRepository.openUrl(tracked.job.url);

    if (openResult.isFailure) {
      return openResult;
    }

    return _applyTrackedJob(trackingRepository.markSeen(tracked.job));
  }

  Future<Result<void>> toggleSaved(TrackedJobEntity tracked) {
    return _applyTrackedJob(
      trackingRepository.setSaved(tracked.job, isSaved: !tracked.isSaved),
    );
  }

  Future<Result<void>> toggleApplied(TrackedJobEntity tracked) {
    return _applyTrackedJob(
      trackingRepository.setApplied(tracked.job, isApplied: !tracked.isApplied),
    );
  }

  Future<Result<void>> _applyTrackedJob(
    Future<Result<TrackedJobEntity>> request,
  ) async {
    final result = await request;

    if (result.isFailure) {
      return Result.failure(result.failure);
    }

    final currentState = store.state;

    if (currentState is TrackedJobsStoreSuccessState) {
      final updated = result.success;

      store.state = TrackedJobsStoreState.success(
        {...currentState.tracked, updated.job.id: updated}
          ..removeWhere((key, value) => value.isEmpty),
      );
    }

    return const Result.success();
  }
}
