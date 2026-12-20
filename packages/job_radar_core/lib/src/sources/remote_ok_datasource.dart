import 'package:dio/dio.dart';

import '../dto/entities/job_entity.dart';
import '../dto/enums/job_source_enum.dart';
import '../dto/params/search_jobs_params_entity.dart';
import '../dto/models/remote_ok_job_model.dart';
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
