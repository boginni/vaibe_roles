import 'package:dio/dio.dart';

import '../entities/job_entity.dart';
import '../enums/job_source_enum.dart';
import '../params/search_jobs_params_entity.dart';
import '../models/himalayas_job_model.dart';
import 'job_source_datasource.dart';

class HimalayasDatasource extends JobSourceDatasource {
  const HimalayasDatasource(this.dio);

  final Dio dio;

  @override
  JobSourceEnum get source => JobSourceEnum.himalayas;

  @override
  Future<List<JobEntity>> search(SearchJobsParamsEntity params) async {
    final response = await dio.get<Map<String, dynamic>>(
      'https://himalayas.app/jobs/api/search',
      queryParameters: {'q': params.primaryKeyword, 'limit': 100},
    );

    final jobs = response.data?['jobs'] as List? ?? const [];

    return jobs
        .whereType<Map<String, dynamic>>()
        .map(HimalayasJobModel.fromJson)
        .toList();
  }
}
