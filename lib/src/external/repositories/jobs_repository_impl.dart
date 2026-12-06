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
      final (radarJobs, state) = await (
        cloud.getActiveJobs(),
        cloud.getRadarState(),
      ).wait;

      return Result.success(_fromRadar(radarJobs, state));
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }

  JobSearchResultEntity _fromRadar(List<RadarJob> radarJobs, RadarState state) {
    final jobs = service.arrange(radarJobs.map((e) => e.job).toList());
    final failed = state.lastRun?.failedSources ?? const {};
    final failedSources = <JobSourceEnum, Failure>{
      for (final source in JobSourceEnum.values)
        if (failed[source.name] case final message?)
          source: ReportedSourceFailure(message, StackTrace.current),
    };

    return JobSearchResultEntity(
      jobs: jobs,
      jobCountBySource: {
        for (final source in JobSourceEnum.values)
          if (source.isSearchable && !failedSources.containsKey(source))
            source: jobs.where((job) => job.source == source).length,
      },
      failedSources: failedSources,
    );
  }
}
