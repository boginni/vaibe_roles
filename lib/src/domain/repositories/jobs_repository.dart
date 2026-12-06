import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:job_radar_core/job_radar_core.dart';

abstract interface class JobsRepository {
  Future<Result<JobSearchResultEntity>> searchJobs(
    SearchJobsParamsEntity params,
  );
}
