import 'package:dio/dio.dart';

import '../entities/job_entity.dart';
import '../enums/job_source_enum.dart';
import '../params/search_jobs_params_entity.dart';
import '../models/working_nomads_job_model.dart';
import 'job_source_datasource.dart';

class WorkingNomadsDatasource extends JobSourceDatasource {
  const WorkingNomadsDatasource(this.dio);

  final Dio dio;

  @override
  JobSourceEnum get source => JobSourceEnum.workingNomads;

  @override
  Future<List<JobEntity>> search(SearchJobsParamsEntity params) async {
    final response = await dio.get<List<dynamic>>(
      'https://www.workingnomads.com/api/exposed_jobs/',
    );

    return (response.data ?? const [])
        .whereType<Map<String, dynamic>>()
        .map(WorkingNomadsJobModel.fromJson)
        .toList();
  }
}
