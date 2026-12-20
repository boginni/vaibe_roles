import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:job_radar_core/job_radar_core.dart';

import '../dto/entities/tracked_job_entity.dart';
import '../dto/params/add_custom_job_params_entity.dart';

abstract interface class JobTrackingRepository {
  Future<Result<Map<String, TrackedJobEntity>>> getTrackedJobs();

  Future<Result<TrackedJobEntity>> markSeen(JobEntity job);

  Future<Result<TrackedJobEntity>> setSaved(
    JobEntity job, {
    required bool isSaved,
  });

  Future<Result<TrackedJobEntity>> setApplied(
    JobEntity job, {
    required bool isApplied,
  });

  Future<Result<TrackedJobEntity>> setDismissed(
    JobEntity job, {
    required bool isDismissed,
  });

  Future<Result<TrackedJobEntity>> addCustomJob(
    AddCustomJobParamsEntity params,
  );
}
