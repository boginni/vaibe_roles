import 'package:dio/dio.dart';

import '../dto/entities/job_entity.dart';
import '../dto/enums/job_source_enum.dart';
import '../dto/params/search_jobs_params_entity.dart';
import '../dto/models/remotar_job_model.dart';
import 'job_source_datasource.dart';

class RemotarDatasource extends JobSourceDatasource {
  const RemotarDatasource(this.dio);

  final Dio dio;

  @override
  JobSourceEnum get source => JobSourceEnum.remotar;

  @override
  Future<List<JobEntity>> search(SearchJobsParamsEntity params) async {
    final response = await dio.get<Map<String, dynamic>>(
      'https://api.remotar.com.br/jobs',
      queryParameters: {'search': params.primaryKeyword},
    );

    final jobs = response.data?['data'] as List? ?? const [];

    return jobs
        .whereType<Map<String, dynamic>>()
        .map(RemotarJobModel.fromJson)
        .toList();
  }
}
