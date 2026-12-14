import 'package:error_handler_with_result/error_handler_with_result.dart';

import 'entities/job_entity.dart';
import 'entities/job_search_result_entity.dart';
import 'enums/job_relevance_enum.dart';
import 'enums/job_source_enum.dart';
import 'params/search_jobs_params_entity.dart';
import 'errors/all_job_sources_failed_failure.dart';
import 'sources/job_source_datasource.dart';

class JobSearchService {
  final List<JobSourceDatasource> datasources;

  const JobSearchService(this.datasources);

  Future<JobSearchResultEntity> search(SearchJobsParamsEntity params) async {
    final outcomes = await Future.wait(
      datasources.map((datasource) => _searchSource(datasource, params)),
    );

    final failedSources = <JobSourceEnum, Failure>{
      for (final outcome in outcomes)
        if (outcome.failure != null) outcome.source: outcome.failure!,
    };

    if (datasources.isNotEmpty && failedSources.length == datasources.length) {
      throw AllJobSourcesFailedFailure(failedSources, StackTrace.current);
    }

    final patterns = params.keywords.map(_keywordPattern).toList();
    final ranked = <JobEntity>[
      for (final outcome in outcomes)
        for (final job in outcome.jobs)
          if (_relevanceOf(job, patterns) case final relevance?)
            job.copyWith(relevance: relevance),
    ];

    final jobs = arrange(ranked);

    final jobCountBySource = <JobSourceEnum, int>{
      for (final datasource in datasources)
        if (!failedSources.containsKey(datasource.source))
          datasource.source: jobs
              .where((job) => job.source == datasource.source)
              .length,
    };

    return JobSearchResultEntity(
      jobs: jobs,
      jobCountBySource: jobCountBySource,
      failedSources: failedSources,
    );
  }

  List<JobEntity> arrange(List<JobEntity> jobs) {
    return _removeDuplicates(jobs)..sort(_newestFirst);
  }

  Future<_SourceOutcome> _searchSource(
    JobSourceDatasource datasource,
    SearchJobsParamsEntity params,
  ) async {
    try {
      return _SourceOutcome(
        source: datasource.source,
        jobs: await datasource.search(params),
      );
    } catch (e, s) {
      final failure = Result<void>.failureFromCatch(e, s).failure;

      return _SourceOutcome(source: datasource.source, failure: failure);
    }
  }

  RegExp _keywordPattern(String keyword) {
    return RegExp(
      '(?<![a-z0-9])${RegExp.escape(keyword.trim())}(?![a-z0-9])',
      caseSensitive: false,
    );
  }

  // Flutter Entertainment (FanDuel, Betfair…) is a betting company that
  // names itself in every posting of its brands.
  static final _bettingCompany = RegExp(
    r'(?<![a-z0-9])flutter\s+(entertainment|uki|uk\s*&|international)',
    caseSensitive: false,
  );
  static final _developerTitle = RegExp(
    '(?<![a-z0-9])(flutter (developer|engineer)|dart)(?![a-z0-9])',
    caseSensitive: false,
  );

  JobRelevanceEnum? _relevanceOf(JobEntity job, List<RegExp> patterns) {
    final isBettingCompany =
        _bettingCompany.hasMatch('${job.title} ${job.description}') &&
        !_developerTitle.hasMatch(job.title);

    if (isBettingCompany) {
      return null;
    }

    if (patterns.any((pattern) => pattern.hasMatch(job.title))) {
      return JobRelevanceEnum.keywordInTitle;
    }

    final body = '${job.description} ${job.tags.join(' ')}';

    if (patterns.any((pattern) => pattern.hasMatch(body))) {
      return JobRelevanceEnum.keywordInDescription;
    }

    return null;
  }

  List<JobEntity> _removeDuplicates(List<JobEntity> jobs) {
    final byKey = <String, JobEntity>{};

    for (final job in jobs) {
      final key = _duplicateKey(job);
      final existing = byKey[key];

      if (existing == null ||
          _rank(job.relevance) < _rank(existing.relevance)) {
        byKey[key] = job;
      }
    }

    return byKey.values.toList();
  }

  int _rank(JobRelevanceEnum? relevance) =>
      relevance?.index ?? JobRelevanceEnum.values.length;

  String _duplicateKey(JobEntity job) {
    String normalize(String value) =>
        value.toLowerCase().replaceAll(RegExp('[^a-z0-9]'), '');

    final company = normalize(job.company);

    if (company.isEmpty) {
      return job.id;
    }

    return '${normalize(job.title)}|$company';
  }

  int _newestFirst(JobEntity a, JobEntity b) {
    final aDate = a.publishedAt;
    final bDate = b.publishedAt;

    if (aDate == null && bDate == null) {
      return 0;
    }

    if (aDate == null) {
      return 1;
    }

    if (bDate == null) {
      return -1;
    }

    return bDate.compareTo(aDate);
  }
}

class _SourceOutcome {
  const _SourceOutcome({
    required this.source,
    this.jobs = const [],
    this.failure,
  });

  final JobSourceEnum source;
  final List<JobEntity> jobs;
  final Failure? failure;
}
