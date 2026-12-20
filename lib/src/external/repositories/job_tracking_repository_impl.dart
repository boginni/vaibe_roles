import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:job_radar_core/job_radar_core.dart';

import '../../domain/dto/entities/tracked_job_entity.dart';
import '../../domain/dto/enums/custom_job_status_enum.dart';
import '../../domain/dto/params/add_custom_job_params_entity.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../domain/repositories/job_tracking_repository.dart';
import '../datasources/cloud_tracking_datasource.dart';
import '../dto/models/tracked_job_model.dart';

class JobTrackingRepositoryImpl implements JobTrackingRepository {
  final CloudTrackingDatasource cloud;
  final AuthRepository auth;
  final DateTime Function() clock;

  const JobTrackingRepositoryImpl(
    this.cloud,
    this.auth, {
    this.clock = DateTime.now,
  });

  @override
  Future<Result<Map<String, TrackedJobEntity>>> getTrackedJobs() async {
    final userResult = await auth.requireUser();

    if (userResult.isFailure) {
      return Result.failure(userResult.failure);
    }

    try {
      final records = await cloud.getAll(userResult.success.uid);

      return Result.success({
        for (final record in records)
          record.job.id: TrackedJobModel.fromRecord(record),
      });
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }

  @override
  Future<Result<TrackedJobEntity>> markSeen(JobEntity job) async {
    final userResult = await auth.requireUser();

    if (userResult.isFailure) {
      return Result.failure(userResult.failure);
    }

    try {
      final uid = userResult.success.uid;
      final record = await cloud.get(uid, job.id);
      final tracked = record == null
          ? TrackedJobEntity(job: job)
          : TrackedJobModel.fromRecord(record);
      final updated = TrackedJobModel.snapshot(
        tracked.isSeen ? tracked : tracked.copyWith(seenAt: clock),
      );

      await cloud.save(uid, updated.toRecord());

      return Result.success(updated);
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }

  @override
  Future<Result<TrackedJobEntity>> setSaved(
    JobEntity job, {
    required bool isSaved,
  }) async {
    final userResult = await auth.requireUser();

    if (userResult.isFailure) {
      return Result.failure(userResult.failure);
    }

    try {
      final uid = userResult.success.uid;
      final record = await cloud.get(uid, job.id);
      final tracked = record == null
          ? TrackedJobEntity(job: job)
          : TrackedJobModel.fromRecord(record);
      final updated = TrackedJobModel.snapshot(
        tracked.copyWith(
          savedAt: () => isSaved ? (tracked.savedAt ?? clock()) : null,
        ),
      );

      await cloud.save(uid, updated.toRecord());

      return Result.success(updated);
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }

  @override
  Future<Result<TrackedJobEntity>> setApplied(
    JobEntity job, {
    required bool isApplied,
  }) async {
    final userResult = await auth.requireUser();

    if (userResult.isFailure) {
      return Result.failure(userResult.failure);
    }

    try {
      final uid = userResult.success.uid;
      final record = await cloud.get(uid, job.id);
      final tracked = record == null
          ? TrackedJobEntity(job: job)
          : TrackedJobModel.fromRecord(record);
      final updated = TrackedJobModel.snapshot(
        tracked.copyWith(
          appliedAt: () => isApplied ? (tracked.appliedAt ?? clock()) : null,
        ),
      );

      await cloud.save(uid, updated.toRecord());

      return Result.success(updated);
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }

  @override
  Future<Result<TrackedJobEntity>> setDismissed(
    JobEntity job, {
    required bool isDismissed,
  }) async {
    final userResult = await auth.requireUser();

    if (userResult.isFailure) {
      return Result.failure(userResult.failure);
    }

    try {
      final uid = userResult.success.uid;
      final record = await cloud.get(uid, job.id);
      final tracked = record == null
          ? TrackedJobEntity(job: job)
          : TrackedJobModel.fromRecord(record);
      final updated = TrackedJobModel.snapshot(
        tracked.copyWith(
          dismissedAt: () =>
              isDismissed ? (tracked.dismissedAt ?? clock()) : null,
        ),
      );

      await cloud.save(uid, updated.toRecord());

      return Result.success(updated);
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }

  @override
  Future<Result<TrackedJobEntity>> addCustomJob(
    AddCustomJobParamsEntity params,
  ) async {
    final userResult = await auth.requireUser();

    if (userResult.isFailure) {
      return Result.failure(userResult.failure);
    }

    final job = JobEntity(
      id: 'manual:${clock().microsecondsSinceEpoch}',
      source: JobSourceEnum.manual,
      title: params.title.trim(),
      company: params.company.trim(),
      location: params.location.trim(),
      url: params.normalizedUrl,
      publishedAt: null,
      description: '',
    );
    final tracked = TrackedJobModel(
      job: job,
      seenAt: params.date,
      savedAt: params.status == CustomJobStatusEnum.saved ? params.date : null,
      appliedAt: params.status == CustomJobStatusEnum.applied
          ? params.date
          : null,
    );

    try {
      await cloud.save(userResult.success.uid, tracked.toRecord());

      return Result.success(tracked);
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }
}
