import 'package:dio/dio.dart';

import '../entities/company_board_entity.dart';
import '../entities/job_entity.dart';
import '../enums/company_board_provider_enum.dart';
import '../enums/job_source_enum.dart';
import '../params/search_jobs_params_entity.dart';
import '../models/ashby_job_model.dart';
import '../models/greenhouse_job_model.dart';
import '../models/lever_job_model.dart';
import '../models/recruitee_job_model.dart';
import 'job_source_datasource.dart';

class CompanyBoardsDatasource extends JobSourceDatasource {
  const CompanyBoardsDatasource(
    this.dio, {
    required this.boards,
  });

  final Dio dio;
  final List<CompanyBoardEntity> boards;

  @override
  JobSourceEnum get source => JobSourceEnum.companyBoards;

  // A dead board (company switched ATS) must not hide the others; the source
  // only fails when every board fails.
  @override
  Future<List<JobEntity>> search(SearchJobsParamsEntity params) async {
    Object? lastError;
    StackTrace? lastStackTrace;
    var failures = 0;

    final results = await Future.wait(
      boards.map((board) async {
        try {
          return await _fetchBoard(board);
        } catch (e, s) {
          failures++;
          lastError = e;
          lastStackTrace = s;
          return const <JobEntity>[];
        }
      }),
    );

    if (boards.isNotEmpty && failures == boards.length) {
      Error.throwWithStackTrace(lastError!, lastStackTrace!);
    }

    return results.expand((element) => element).toList();
  }

  Future<List<JobEntity>> _fetchBoard(CompanyBoardEntity board) async {
    switch (board.provider) {
      case CompanyBoardProviderEnum.greenhouse:
        final response = await dio.get<Map<String, dynamic>>(
          'https://boards-api.greenhouse.io/v1/boards/${board.slug}/jobs',
          queryParameters: {'content': true},
        );
        final jobs = response.data?['jobs'] as List? ?? const [];

        return jobs
            .whereType<Map<String, dynamic>>()
            .map(
              (json) => GreenhouseJobModel.fromJson(
                json,
                companyName: board.companyName,
              ),
            )
            .toList();
      case CompanyBoardProviderEnum.lever:
        final response = await dio.get<List<dynamic>>(
          'https://api.lever.co/v0/postings/${board.slug}',
          queryParameters: {'mode': 'json'},
        );

        return (response.data ?? const [])
            .whereType<Map<String, dynamic>>()
            .map(
              (json) => LeverJobModel.fromJson(
                json,
                companyName: board.companyName,
              ),
            )
            .toList();
      case CompanyBoardProviderEnum.ashby:
        final response = await dio.get<Map<String, dynamic>>(
          'https://api.ashbyhq.com/posting-api/job-board/${board.slug}',
        );
        final jobs = response.data?['jobs'] as List? ?? const [];

        return jobs
            .whereType<Map<String, dynamic>>()
            .map(
              (json) => AshbyJobModel.fromJson(
                json,
                companyName: board.companyName,
              ),
            )
            .toList();
      case CompanyBoardProviderEnum.recruitee:
        final response = await dio.get<Map<String, dynamic>>(
          'https://${board.slug}.recruitee.com/api/offers/',
        );
        final jobs = response.data?['offers'] as List? ?? const [];

        return jobs
            .whereType<Map<String, dynamic>>()
            .map(
              (json) => RecruiteeJobModel.fromJson(
                json,
                companyName: board.companyName,
              ),
            )
            .toList();
    }
  }
}
