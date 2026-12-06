import 'package:dio/dio.dart';

import '../entities/job_entity.dart';
import '../enums/job_source_enum.dart';
import '../params/search_jobs_params_entity.dart';
import '../models/remote_ok_job_model.dart';
import 'job_source_datasource.dart';

class RemoteOkDatasource extends JobSourceDatasource {
  const RemoteOkDatasource(this.dio);

  final Dio dio;

  @override
  JobSourceEnum get source => JobSourceEnum.remoteOk;

  @override
  Future<List<JobEntity>> search(SearchJobsParamsEntity params) async {
    final response = await dio.get<List<dynamic>>(
      'https://remoteok.com/api',
      queryParameters: {'tag': params.primaryKeyword},
    );

    return (response.data ?? const [])
        .whereType<Map<String, dynamic>>()
        .where((json) => json.containsKey('position'))
        .map(RemoteOkJobModel.fromJson)
        .toList();
  }
}
