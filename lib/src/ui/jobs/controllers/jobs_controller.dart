import 'dart:async';

import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:job_radar_core/job_radar_core.dart';

import '../../../domain/dto/entities/tracked_job_entity.dart';
import '../../../domain/repositories/device_runtime_repository.dart';
import '../../../domain/repositories/job_tracking_repository.dart';
import '../../../domain/repositories/jobs_repository.dart';
import 'jobs_filters.dart';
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

    final current = store.state;
    final filters = current is JobsStoreSuccessState
        ? current.filters
        : const JobsFilters();

    if (current is! JobsStoreSuccessState) {
      store.state = JobsStoreState.loading();
    }

    final (jobsResult, trackedResult) = await (
      jobsRepository.searchJobs(const SearchJobsParamsEntity()),
      trackingRepository.getTrackedJobs(),
    ).wait;

    for (final result in [jobsResult, trackedResult]) {
      if (result.isFailure) {
        store.state = JobsStoreState.failure(result.failure);
        result.failure.throwError();
      }
    }

    store.state = JobsStoreState.success(
      jobsResult.success,
      filters: filters,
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

    final current = store.state;

    if (current is JobsStoreSuccessState) {
      store.state = current.copyWith(tracked: result.success);
    }
  }

  Future<Result<void>> checkNow() => radarStatusController.checkNow();

  Future<Result<void>> signOut() async {
    return radarStatusController.signOut();
  }

  void updateFilters(JobsFilters filters) {
    final current = store.state;

    if (current is! JobsStoreSuccessState) {
      return;
    }

    store.state = current.copyWith(filters: filters);
  }

  void clearSearch() {
    store.searchController.clear();

    final current = store.state;

    if (current is JobsStoreSuccessState) {
      updateFilters(current.filters.copyWith(text: ''));
    }
  }

  void clearFilters() {
    store.searchController.clear();
    updateFilters(const JobsFilters());
  }

  Future<Result<void>> openJob(JobEntity job) async {
    final opened = await runtimeRepository.openUrl(job.url);

    if (opened.isFailure) {
      return opened;
    }

    return _track(trackingRepository.markSeen(job), job.id);
  }

  Future<Result<void>> toggleSaved(JobEntity job) {
    final isSaved = _trackedOf(job)?.isSaved ?? false;

    return _track(
      trackingRepository.setSaved(job, saved: !isSaved),
      job.id,
    );
  }

  Future<Result<void>> toggleApplied(JobEntity job) {
    final isApplied = _trackedOf(job)?.isApplied ?? false;

    return _track(
      trackingRepository.setApplied(job, applied: !isApplied),
      job.id,
    );
  }

  TrackedJobEntity? _trackedOf(JobEntity job) {
    final current = store.state;

    return current is JobsStoreSuccessState ? current.tracked[job.id] : null;
  }

  Future<Result<void>> _track(
    Future<Result<TrackedJobEntity>> request,
    String jobId,
  ) async {
    final result = await request;

    if (result.isFailure) {
      return Result.failure(result.failure);
    }

    final current = store.state;

    if (current is JobsStoreSuccessState) {
      final updated = result.success;
      store.state = current.copyWith(
        tracked: {...current.tracked, jobId: updated}
          ..removeWhere((key, value) => value.isEmpty),
      );
    }

    return const Result.success();
  }
}
