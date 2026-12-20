import 'dart:async';

import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:job_radar_core/job_radar_core.dart';

import '../../../domain/dto/entities/tracked_job_entity.dart';
import '../../../domain/repositories/device_runtime_repository.dart';
import '../../../domain/repositories/job_tracking_repository.dart';
import '../../../domain/repositories/jobs_repository.dart';
import 'jobs_filters_params.dart';
import 'jobs_store.dart';
import 'radar_status_controller.dart';

class JobsController {
  final JobsRepository jobsRepository;
  final JobTrackingRepository trackingRepository;
  final DeviceRuntimeRepository runtimeRepository;
  final JobsStore store;
  final RadarStatusController radarStatusController;

  const JobsController(
    this.jobsRepository,
    this.trackingRepository,
    this.runtimeRepository, {
    required this.store,
    required this.radarStatusController,
  });

  Future<void> load() async {
    unawaited(radarStatusController.load());

    if (store.state is! JobsStoreSuccessState) {
      store.state = JobsStoreState.loading();
    }

    final pendingJobsResult = jobsRepository.searchJobs(
      const SearchJobsParamsEntity(),
    );
    final trackedResult = await trackingRepository.getTrackedJobs();
    final jobsResult = await pendingJobsResult;

    for (final result in [jobsResult, trackedResult]) {
      if (result.isFailure) {
        store.state = JobsStoreState.failure(result.failure);
        result.failure.throwError();
      }
    }

    store.state = JobsStoreState.success(
      jobsResult.success,
      tracked: trackedResult.success,
    );
  }

  Future<void> reloadTracking() async {
    if (store.state is! JobsStoreSuccessState) {
      return;
    }

    final result = await trackingRepository.getTrackedJobs();

    if (result.isFailure) {
      result.failure.throwError();
    }

    final currentState = store.state;

    if (currentState is JobsStoreSuccessState) {
      store.state = currentState.copyWith(tracked: result.success);
    }
  }

  Future<Result<void>> checkNow() => radarStatusController.checkNow();

  void updateFilters(JobsFiltersParams filters) {
    store.filters = filters;
  }

  void clearSearch() {
    store.searchController.clear();
    updateFilters(store.filters.copyWith(text: ''));
  }

  void clearFilters() {
    store.searchController.clear();
    updateFilters(const JobsFiltersParams());
  }

  Future<Result<void>> openJob(JobEntity job) async {
    final openResult = await runtimeRepository.openUrl(job.url);

    if (openResult.isFailure) {
      return openResult;
    }

    return _trackJob(trackingRepository.markSeen(job), job.id);
  }

  Future<Result<void>> toggleSaved(JobEntity job) {
    final isSaved = _trackedOf(job)?.isSaved ?? false;

    return _trackJob(
      trackingRepository.setSaved(job, isSaved: !isSaved),
      job.id,
    );
  }

  Future<Result<void>> toggleApplied(JobEntity job) {
    final isApplied = _trackedOf(job)?.isApplied ?? false;

    return _trackJob(
      trackingRepository.setApplied(job, isApplied: !isApplied),
      job.id,
    );
  }

  Future<Result<void>> toggleDismissed(JobEntity job) {
    final isDismissed = _trackedOf(job)?.isDismissed ?? false;

    return _trackJob(
      trackingRepository.setDismissed(job, isDismissed: !isDismissed),
      job.id,
    );
  }

  TrackedJobEntity? _trackedOf(JobEntity job) {
    final currentState = store.state;

    return currentState is JobsStoreSuccessState
        ? currentState.tracked[job.id]
        : null;
  }

  Future<Result<void>> _trackJob(
    Future<Result<TrackedJobEntity>> request,
    String jobId,
  ) async {
    final result = await request;

    if (result.isFailure) {
      return Result.failure(result.failure);
    }

    final currentState = store.state;

    if (currentState is JobsStoreSuccessState) {
      final updated = result.success;

      store.state = currentState.copyWith(
        tracked: {...currentState.tracked, jobId: updated}
          ..removeWhere((key, value) => value.isEmpty),
      );
    }

    return const Result.success();
  }
}
