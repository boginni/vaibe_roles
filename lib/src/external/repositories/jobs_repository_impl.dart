import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:job_radar_cloud/job_radar_cloud.dart';
import 'package:job_radar_core/job_radar_core.dart';

import '../../domain/repositories/jobs_repository.dart';
import '../datasources/cloud_jobs_datasource.dart';

class JobsRepositoryImpl implements JobsRepository {
  final JobSearchService service;
  final CloudJobsDatasource cloud;

  const JobsRepositoryImpl(this.service, this.cloud);

  @override
  Future<Result<JobSearchResultEntity>> searchJobs(
    SearchJobsParamsEntity params,
  ) async {
    try {
      final radarJobs = await cloud.getActiveJobs();
      final state = await cloud.getRadarState();
      final jobs = service.arrange(
        radarJobs.map((radarJob) => radarJob.job).toList(),
      );
      final failedMessages = state.lastRun?.failedSources ?? const {};
      final failedSources = <JobSourceEnum, Failure>{};
      final jobCountBySource = <JobSourceEnum, int>{};

      for (final source in JobSourceEnum.values) {
        final failedMessage = failedMessages[source.name];

        if (failedMessage != null) {
          failedSources[source] = ReportedSourceFailure(
            failedMessage,
            StackTrace.current,
          );
        } else if (source.isSearchable) {
          jobCountBySource[source] = jobs
              .where((job) => job.source == source)
              .length;
        }
      }

      return Result.success(
        JobSearchResultEntity(
          jobs: jobs,
          jobCountBySource: jobCountBySource,
          failedSources: failedSources,
        ),
      );
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }
}
