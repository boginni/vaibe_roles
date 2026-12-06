import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../../../domain/dto/entities/tracked_job_entity.dart';
import '../../../domain/repositories/device_runtime_repository.dart';
import '../../../domain/repositories/job_tracking_repository.dart';
import 'tracked_jobs_store.dart';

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
    final current = store.state;
    final tab = current is TrackedJobsStoreSuccessState
        ? current.tab
        : TrackedJobsTabEnum.saved;

    if (current is! TrackedJobsStoreSuccessState) {
      store.state = TrackedJobsStoreState.loading();
    }

    final result = await trackingRepository.getTrackedJobs();

    if (result.isFailure) {
      store.state = TrackedJobsStoreState.failure(result.failure);
      result.failure.throwError();
    }

    store.state = TrackedJobsStoreState.success(result.success, tab: tab);
  }

  void selectTab(TrackedJobsTabEnum tab) {
    final current = store.state;

    if (current is TrackedJobsStoreSuccessState) {
      store.state = TrackedJobsStoreState.success(current.tracked, tab: tab);
    }
  }

  Future<void> onJobAdded(TrackedJobsTabEnum tab) async {
    await load();
    selectTab(tab);
  }

  Future<Result<void>> openJob(TrackedJobEntity tracked) async {
    if (tracked.job.url.isEmpty) {
      return const Result.success();
    }

    final opened = await runtimeRepository.openUrl(tracked.job.url);

    if (opened.isFailure) {
      return opened;
    }

    return _apply(trackingRepository.markSeen(tracked.job));
  }

  Future<Result<void>> toggleSaved(TrackedJobEntity tracked) {
    return _apply(
      trackingRepository.setSaved(tracked.job, saved: !tracked.isSaved),
    );
  }

  Future<Result<void>> toggleApplied(TrackedJobEntity tracked) {
    return _apply(
      trackingRepository.setApplied(tracked.job, applied: !tracked.isApplied),
    );
  }

  Future<Result<void>> _apply(Future<Result<TrackedJobEntity>> request) async {
    final result = await request;

    if (result.isFailure) {
      return Result.failure(result.failure);
    }

    final current = store.state;

    if (current is TrackedJobsStoreSuccessState) {
      final updated = result.success;
      store.state = TrackedJobsStoreState.success(
        {...current.tracked, updated.job.id: updated}
          ..removeWhere((key, value) => value.isEmpty),
        tab: current.tab,
      );
    }

    return const Result.success();
  }
}
