import 'package:dio/dio.dart';

import '../dto/entities/job_entity.dart';
import '../dto/enums/job_source_enum.dart';
import '../dto/params/search_jobs_params_entity.dart';
import '../dto/models/jobicy_job_model.dart';
import 'job_source_datasource.dart';

class JobicyDatasource extends JobSourceDatasource {
  const JobicyDatasource(this.dio);

  final Dio dio;

  @override
  JobSourceEnum get source => JobSourceEnum.jobicy;

  @override
  Future<List<JobEntity>> search(SearchJobsParamsEntity params) async {
    final response = await dio.get<Map<String, dynamic>>(
      'https://jobicy.com/api/jobs',
      queryParameters: {'tag': params.primaryKeyword, 'count': 50},
    );

    final jobs = response.data?['jobs'] as List? ?? const [];

    return jobs
        .whereType<Map<String, dynamic>>()
        .map(JobicyJobModel.fromJson)
        .toList();
  }
}
