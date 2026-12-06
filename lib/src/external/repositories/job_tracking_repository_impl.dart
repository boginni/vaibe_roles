import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:job_radar_cloud/job_radar_cloud.dart';
import 'package:job_radar_core/job_radar_core.dart';

import '../../domain/dto/entities/tracked_job_entity.dart';
import '../../domain/dto/enums/custom_job_status_enum.dart';
import '../../domain/dto/params/add_custom_job_params_entity.dart';
import '../../domain/repositories/job_tracking_repository.dart';
import '../datasources/auth_session_datasource.dart';
import '../datasources/cloud_tracking_datasource.dart';
import '../datasources/job_tracking_datasource.dart';

class JobTrackingRepositoryImpl implements JobTrackingRepository {
  final JobTrackingDatasource local;
  final CloudTrackingDatasource cloud;
  final AuthSessionDatasource auth;
  final DateTime Function() clock;

  const JobTrackingRepositoryImpl(
    this.local,
    this.cloud,
    this.auth, {
    this.clock = DateTime.now,
  });

  @override
  Future<Result<Map<String, TrackedJobEntity>>> getTrackedJobs() async {
    try {
      final uid = await _uid();

      if (uid == null) {
        return Result.success(await local.getAll());
      }

      await _moveLocalToCloud(uid);

      return Result.success({
        for (final record in await cloud.getAll(uid))
          record.job.id: _fromRecord(record),
      });
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }

  @override
  Future<Result<TrackedJobEntity>> markSeen(JobEntity job) {
    return _update(
      job,
      (current) => current.isSeen ? current : current.copyWith(seenAt: clock),
    );
  }

  @override
  Future<Result<TrackedJobEntity>> setSaved(
    JobEntity job, {
    required bool saved,
  }) {
    return _update(
      job,
      (current) => current.copyWith(
        savedAt: () => saved ? (current.savedAt ?? clock()) : null,
      ),
    );
  }

  @override
  Future<Result<TrackedJobEntity>> setApplied(
    JobEntity job, {
    required bool applied,
  }) {
    return _update(
      job,
      (current) => current.copyWith(
        appliedAt: () => applied ? (current.appliedAt ?? clock()) : null,
      ),
    );
  }

  @override
  Future<Result<TrackedJobEntity>> addCustomJob(
    AddCustomJobParamsEntity params,
  ) async {
    final job = JobEntity(
      id: 'manual:${clock().microsecondsSinceEpoch}',
      source: JobSourceEnum.manual,
      title: params.title.trim(),
      company: params.company.trim(),
      location: params.location.trim(),
      url: _normalizeUrl(params.url),
      publishedAt: null,
      description: '',
    );
    final tracked = TrackedJobEntity(
      job: job,
      seenAt: params.date,
      savedAt: params.status == CustomJobStatusEnum.saved ? params.date : null,
      appliedAt: params.status == CustomJobStatusEnum.applied
          ? params.date
          : null,
    );

    try {
      await _store(await _uid(), tracked);

      return Result.success(tracked);
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }

  Future<Result<TrackedJobEntity>> _update(
    JobEntity job,
    TrackedJobEntity Function(TrackedJobEntity current) change,
  ) async {
    try {
      final uid = await _uid();
      final TrackedJobEntity? existing;

      if (uid == null) {
        existing = (await local.getAll())[job.id];
      } else {
        final record = await cloud.get(uid, job.id);
        existing = record == null ? null : _fromRecord(record);
      }

      final updated = change(
        existing ?? TrackedJobEntity(job: job),
      ).copyWith(job: _snapshot(job));
      await _store(uid, updated);

      return Result.success(updated);
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }

  Future<void> _store(String? uid, TrackedJobEntity tracked) async {
    if (uid == null) {
      if (tracked.isEmpty) {
        await local.remove(tracked.job.id);
      } else {
        await local.put(tracked);
      }

      return;
    }

    if (tracked.isEmpty) {
      await cloud.remove(uid, tracked.job.id);
    } else {
      await cloud.put(uid, _toRecord(tracked));
    }
  }

  Future<void> _moveLocalToCloud(String uid) async {
    final pending = await local.getAll();

    if (pending.isEmpty) {
      return;
    }

    for (final tracked in pending.values) {
      final existing = await cloud.get(uid, tracked.job.id);

      await cloud.put(
        uid,
        TrackedJobRecord(
          job: tracked.job,
          seenAt: _earliest(existing?.seenAt, tracked.seenAt),
          savedAt: _earliest(existing?.savedAt, tracked.savedAt),
          appliedAt: _earliest(existing?.appliedAt, tracked.appliedAt),
        ),
      );
    }

    await local.clear();
  }

  Future<String?> _uid() async => (await auth.current())?.uid;

  DateTime? _earliest(DateTime? a, DateTime? b) {
    if (a == null || b == null) {
      return a ?? b;
    }

    return a.isBefore(b) ? a : b;
  }

  TrackedJobEntity _fromRecord(TrackedJobRecord record) {
    return TrackedJobEntity(
      job: record.job,
      seenAt: record.seenAt?.toLocal(),
      savedAt: record.savedAt?.toLocal(),
      appliedAt: record.appliedAt?.toLocal(),
    );
  }

  TrackedJobRecord _toRecord(TrackedJobEntity tracked) {
    return TrackedJobRecord(
      job: tracked.job,
      seenAt: tracked.seenAt,
      savedAt: tracked.savedAt,
      appliedAt: tracked.appliedAt,
    );
  }

  String _normalizeUrl(String url) {
    final trimmed = url.trim();

    if (trimmed.isEmpty || trimmed.startsWith(RegExp('https?://'))) {
      return trimmed;
    }

    return 'https://$trimmed';
  }

  JobEntity _snapshot(JobEntity job) {
    return JobEntity(
      id: job.id,
      source: job.source,
      title: job.title,
      company: job.company,
      location: job.location,
      url: job.url,
      publishedAt: job.publishedAt,
      description: '',
      isRemote: job.isRemote,
      salary: job.salary,
      logoUrl: job.logoUrl,
    );
  }
}
