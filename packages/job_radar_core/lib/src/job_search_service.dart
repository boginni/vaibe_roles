import 'package:error_handler_with_result/error_handler_with_result.dart';

import 'dto/entities/job_entity.dart';
import 'dto/entities/job_search_result_entity.dart';
import 'dto/enums/job_relevance_enum.dart';
import 'dto/enums/job_source_enum.dart';
import 'dto/params/search_jobs_params_entity.dart';
import 'errors/all_job_sources_failed_failure.dart';
import 'records/source_outcome_record.dart';
import 'sources/job_source_datasource.dart';

class JobSearchService {
  final List<JobSourceDatasource> datasources;

  const JobSearchService(this.datasources);

  Future<JobSearchResultEntity> search(SearchJobsParamsEntity params) async {
    final outcomes = await Future.wait(
      datasources.map((datasource) => _searchSource(datasource, params)),
    );

    final failedSources = <JobSourceEnum, Failure>{};

    for (final outcome in outcomes) {
      final failure = outcome.failure;

      if (failure != null) {
        failedSources[outcome.source] = failure;
      }
    }

    if (datasources.isNotEmpty && failedSources.length == datasources.length) {
      throw AllJobSourcesFailedFailure(failedSources, StackTrace.current);
    }

    final patterns = params.keywords.map(_keywordPattern).toList();
    final ranked = <JobEntity>[];

    for (final job in outcomes.expand((outcome) => outcome.jobs)) {
      final relevance = _relevanceOf(job, patterns);

      if (relevance != null) {
        ranked.add(job.copyWith(relevance: relevance));
      }
    }

    final jobs = arrange(ranked);

    final reachedSources = datasources
        .map((datasource) => datasource.source)
        .where((source) => failedSources.containsKey(source) == false);
    final jobCountBySource = <JobSourceEnum, int>{
      for (final source in reachedSources)
        source: jobs.where((job) => job.source == source).length,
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

  Future<SourceOutcomeRecord> _searchSource(
    JobSourceDatasource datasource,
    SearchJobsParamsEntity params,
  ) async {
    try {
      return SourceOutcomeRecord(
        source: datasource.source,
        jobs: await datasource.search(params),
      );
    } catch (e, s) {
      final failure = Result<void>.failureFromCatch(e, s).failure;

      return SourceOutcomeRecord(source: datasource.source, failure: failure);
    }
  }

  RegExp _keywordPattern(String keyword) {
    return RegExp(
      '(?<![a-z0-9])${RegExp.escape(keyword.trim())}(?![a-z0-9])',
      caseSensitive: false,
    );
  }

  /// A pattern for the betting company named in [JobEntity] postings.
  ///
  /// QUIRK: Flutter Entertainment (FanDuel, Betfair…) is a betting company
  /// that names itself in every posting of its brands.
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
      final duplicateKey = _duplicateKey(job);
      final existing = byKey[duplicateKey];
      final isBetterRanked =
          existing == null ||
          _relevanceRank(job.relevance) < _relevanceRank(existing.relevance);

      if (isBetterRanked) {
        byKey[duplicateKey] = job;
      }
    }

    return byKey.values.toList();
  }

  int _relevanceRank(JobRelevanceEnum? relevance) =>
      relevance?.index ?? JobRelevanceEnum.values.length;

  String _duplicateKey(JobEntity job) {
    String normalize(String text) =>
        text.toLowerCase().replaceAll(RegExp('[^a-z0-9]'), '');

    final company = normalize(job.company);

    if (company.isEmpty) {
      return job.id;
    }

    return '${normalize(job.title)}|$company';
  }

  int _newestFirst(JobEntity leftJob, JobEntity rightJob) {
    final aDate = leftJob.publishedAt;
    final bDate = rightJob.publishedAt;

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
