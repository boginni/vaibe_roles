import 'package:app_template/src/external/datasources/cloud_jobs_datasource.dart';
import 'package:app_template/src/external/repositories/jobs_repository_impl.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:job_radar_cloud/job_radar_cloud.dart';
import 'package:job_radar_core/job_radar_core.dart';

class FakeCloudJobs extends Fake implements CloudJobsDatasource {
  List<RadarJob> jobs = [];
  RadarState state = const RadarState();

  @override
  Future<List<RadarJob>> getActiveJobs() async => jobs;

  @override
  Future<RadarState> getRadarState() async => state;
}

JobEntity job(String id, JobSourceEnum source, String company) {
  return JobEntity(
    id: id,
    source: source,
    title: 'Flutter Developer',
    company: company,
    location: '',
    url: 'https://example.com/$id',
    publishedAt: DateTime.utc(2026, 12, 1),
    description: '',
    relevance: JobRelevanceEnum.keywordInTitle,
  );
}

void main() {
  late FakeCloudJobs cloud;
  late JobsRepositoryImpl repository;

  setUp(() {
    cloud = FakeCloudJobs();
    repository = JobsRepositoryImpl(const JobSearchService([]), cloud);
  });

  RadarJob radarJob(JobEntity job) => RadarJob(
    job: job,
    firstSeenAt: DateTime.utc(2026, 12, 2),
    lastSeenAt: DateTime.utc(2026, 12, 6),
    isActive: true,
  );

  test(
    'given a radar that never ran '
    'when jobs are searched '
    'then returns no jobs and no failed sources',
    () async {
      final result = (await repository.searchJobs(
        const SearchJobsParamsEntity(),
      )).success;

      expect(result.jobs, isEmpty);
      expect(result.failedSources, isEmpty);
    },
  );

  test(
    'given a radar that already ran '
    'when jobs are searched '
    'then shows the shared findings without duplicates '
    'and the sources the last run could not reach',
    () async {
      cloud
        ..jobs = [
          radarJob(job('remotive:1', JobSourceEnum.remotive, 'Acme')),
          radarJob(job('himalayas:1', JobSourceEnum.himalayas, 'ACME')),
        ]
        ..state = RadarState(
          lastRun: RadarRun(
            trigger: RunTriggerEnum.regular,
            startedAt: DateTime.utc(2026, 12, 6),
            failedSources: const {'remoteOk': 'timeout'},
          ),
        );

      final result = (await repository.searchJobs(
        const SearchJobsParamsEntity(),
      )).success;

      expect(result.jobs, hasLength(1));
      expect(result.failedSources.keys, [JobSourceEnum.remoteOk]);
      expect(
        result.jobCountBySource.containsKey(JobSourceEnum.manual),
        isFalse,
      );
    },
  );
}
