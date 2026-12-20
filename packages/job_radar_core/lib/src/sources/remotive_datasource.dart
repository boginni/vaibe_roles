import 'package:dio/dio.dart';

import '../dto/entities/job_entity.dart';
import '../dto/enums/job_source_enum.dart';
import '../dto/params/search_jobs_params_entity.dart';
import '../dto/models/remotive_job_model.dart';
import 'job_source_datasource.dart';

class RemotiveDatasource extends JobSourceDatasource {
  const RemotiveDatasource(this.dio);

  final Dio dio;

  @override
  JobSourceEnum get source => JobSourceEnum.remotive;

  @override
  Future<List<JobEntity>> search(SearchJobsParamsEntity params) async {
    final response = await dio.get<Map<String, dynamic>>(
      'https://remotive.com/api/remote-jobs',
      queryParameters: {'search': params.primaryKeyword},
    );

    final jobs = response.data?['jobs'] as List? ?? const [];

    return jobs
        .whereType<Map<String, dynamic>>()
        .map(RemotiveJobModel.fromJson)
        .toList();
  }
}
