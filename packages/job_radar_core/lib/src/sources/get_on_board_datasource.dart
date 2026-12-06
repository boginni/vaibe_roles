import 'package:dio/dio.dart';

import '../entities/job_entity.dart';
import '../enums/job_source_enum.dart';
import '../params/search_jobs_params_entity.dart';
import '../models/get_on_board_job_model.dart';
import 'job_source_datasource.dart';

class GetOnBoardDatasource extends JobSourceDatasource {
  const GetOnBoardDatasource(this.dio);

  final Dio dio;

  @override
  JobSourceEnum get source => JobSourceEnum.getOnBoard;

  @override
  Future<List<JobEntity>> search(SearchJobsParamsEntity params) async {
    final response = await dio.get<Map<String, dynamic>>(
      'https://www.getonbrd.com/api/v0/search/jobs',
      queryParameters: {
        'query': params.primaryKeyword,
        'per_page': 100,
        'expand': '["company"]',
      },
    );

    final jobs = response.data?['data'] as List? ?? const [];

    return jobs
        .whereType<Map<String, dynamic>>()
        .map(GetOnBoardJobModel.fromJson)
        .toList();
  }
}
