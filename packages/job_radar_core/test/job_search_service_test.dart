import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:job_radar_core/job_radar_core.dart';
import 'package:test/test.dart' hide TestFailure;

class FakeJobSourceDatasource extends JobSourceDatasource {
  FakeJobSourceDatasource(
    this.source, {
    this.jobs = const [],
    this.error,
  });

  @override
  final JobSourceEnum source;
  final List<JobEntity> jobs;
  final Exception? error;

  @override
  Future<List<JobEntity>> search(SearchJobsParamsEntity params) async {
    if (error != null) {
      throw error!;
    }

    return jobs;
  }
}

JobEntity job(
  String id, {
  JobSourceEnum source = JobSourceEnum.remotive,
  String title = 'Flutter Developer',
  String company = 'Acme',
  String description = '',
  DateTime? publishedAt,
}) {
  return JobEntity(
    id: id,
    source: source,
    title: title,
    company: company,
    location: '',
    url: 'https://example.com/$id',
    publishedAt: publishedAt,
    description: description,
  );
}

void main() {
  const params = SearchJobsParamsEntity();

  test(
    'given jobs with the keyword in title, description or nowhere '
    'when search is called '
    'then keeps only matching jobs and ranks them',
    () async {
      final service = JobSearchService([
        FakeJobSourceDatasource(
          JobSourceEnum.remotive,
          jobs: [
            job('a', title: 'Senior Flutter Engineer', company: 'A'),
            job(
              'b',
              title: 'Mobile Engineer',
              company: 'B',
              description: 'We use Flutter and Dart',
            ),
            job(
              'c',
              title: 'Backend Engineer',
              company: 'C',
              description: 'Go and Postgres',
            ),
            job('d', title: 'Fluttering wings designer', company: 'D'),
          ],
        ),
      ]);

      final result = await service.search(params);

      final byId = {for (final j in result.jobs) j.id: j.relevance};
      expect(byId, {
        'a': JobRelevanceEnum.keywordInTitle,
        'b': JobRelevanceEnum.keywordInDescription,
      });
    },
  );

  test(
    'given the same job in two sources '
    'when search is called '
    'then keeps one copy, preferring the title match',
    () async {
      final service = JobSearchService([
        FakeJobSourceDatasource(
          JobSourceEnum.remotive,
          jobs: [
            job(
              'r1',
              title: 'Mobile Dev',
              company: 'Acme Inc',
              description: 'flutter',
            ),
          ],
        ),
        FakeJobSourceDatasource(
          JobSourceEnum.himalayas,
          jobs: [
            job(
              'h1',
              source: JobSourceEnum.himalayas,
              title: 'Mobile Dev',
              company: 'ACME, Inc.',
              description: 'flutter',
            ),
            job(
              'h2',
              source: JobSourceEnum.himalayas,
              title: 'Flutter Dev',
              company: '',
            ),
            job(
              'h3',
              source: JobSourceEnum.himalayas,
              title: 'Flutter Dev',
              company: '',
            ),
          ],
        ),
      ]);

      final result = await service.search(params);

      expect(
        result.jobs.map((e) => e.id),
        unorderedEquals(['r1', 'h2', 'h3']),
      );
    },
  );

  test(
    'given jobs with and without dates '
    'when search is called '
    'then sorts newest first with undated last',
    () async {
      final service = JobSearchService([
        FakeJobSourceDatasource(
          JobSourceEnum.remotive,
          jobs: [
            job('old', company: '1', publishedAt: DateTime.utc(2026, 1, 1)),
            job('none', company: '2'),
            job('new', company: '3', publishedAt: DateTime.utc(2026, 12, 1)),
          ],
        ),
      ]);

      final result = await service.search(params);

      expect(result.jobs.map((e) => e.id), ['new', 'old', 'none']);
    },
  );

  test(
    'given one failing source '
    'when search is called '
    'then returns the other jobs and reports the failure',
    () async {
      final service = JobSearchService([
        FakeJobSourceDatasource(JobSourceEnum.remotive, jobs: [job('a')]),
        FakeJobSourceDatasource(
          JobSourceEnum.remoteOk,
          error: const TestFailure(),
        ),
      ]);

      final result = await service.search(params);

      expect(result.jobs, hasLength(1));
      expect(result.failedSources.keys, [JobSourceEnum.remoteOk]);
      expect(
        result.failedSources[JobSourceEnum.remoteOk],
        isA<TestFailure>(),
      );
      expect(result.jobCountBySource, {JobSourceEnum.remotive: 1});
    },
  );

  test(
    'given every source failing '
    'when search is called '
    'then throws AllJobSourcesFailedFailure',
    () async {
      final service = JobSearchService([
        FakeJobSourceDatasource(JobSourceEnum.remotive, error: Exception('x')),
        FakeJobSourceDatasource(
          JobSourceEnum.remoteOk,
          error: const TestFailure(),
        ),
      ]);

      await expectLater(
        service.search(params),
        throwsA(
          isA<AllJobSourcesFailedFailure>()
              .having((e) => e.failures.keys, 'sources', [
                JobSourceEnum.remotive,
                JobSourceEnum.remoteOk,
              ])
              .having(
                (e) => e.failures[JobSourceEnum.remotive],
                'remotive failure',
                isA<UnknownFailure>(),
              ),
        ),
      );
    },
  );

  test(
    'given stored jobs, some without relevance '
    'when arrange is called '
    'then removes duplicates preferring a known relevance and sorts newest first',
    () {
      const service = JobSearchService([]);
      final jobs = service.arrange([
        job('old', company: 'A', publishedAt: DateTime.utc(2026, 1, 1)),
        job('dup', company: 'B', publishedAt: DateTime.utc(2026, 6, 1)),
        job(
          'ranked',
          company: 'B',
          publishedAt: DateTime.utc(2026, 6, 1),
        ).copyWith(relevance: JobRelevanceEnum.keywordInTitle),
        job('new', company: 'C', publishedAt: DateTime.utc(2026, 12, 1)),
      ]);

      expect(jobs.map((e) => e.id), ['new', 'ranked', 'old']);
    },
  );

  test(
    'given postings from the betting company Flutter Entertainment '
    'when search is called '
    'then drops them but keeps its Flutter developer jobs',
    () async {
      const about = 'FanDuel is part of Flutter Entertainment plc.';
      final service = JobSearchService([
        FakeJobSourceDatasource(
          JobSourceEnum.jobicy,
          jobs: [
            job('a', title: 'VIP Account Manager', description: about),
            job('b', title: 'Programme Manager - Flutter UKI'),
            job('c', title: 'Senior Flutter Developer', description: about),
          ],
        ),
      ]);

      final result = await service.search(params);

      expect(result.jobs.map((e) => e.id), ['c']);
    },
  );
}
