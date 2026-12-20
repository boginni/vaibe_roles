import 'package:dio/dio.dart';

import '../dto/entities/company_board_entity.dart';
import '../dto/entities/job_entity.dart';
import '../dto/enums/company_board_provider_enum.dart';
import '../dto/enums/job_source_enum.dart';
import '../dto/params/search_jobs_params_entity.dart';
import '../dto/models/ashby_job_model.dart';
import '../dto/models/greenhouse_job_model.dart';
import '../dto/models/lever_job_model.dart';
import '../dto/models/recruitee_job_model.dart';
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

  /// Searches every board in [boards], failing only when all of them fail.
  ///
  /// QUIRK: a dead board (company switched ATS) must not hide the others.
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
