import 'package:dio/dio.dart';

import '../dto/entities/job_entity.dart';
import '../dto/enums/job_source_enum.dart';
import '../dto/params/search_jobs_params_entity.dart';
import '../dto/models/working_nomads_job_model.dart';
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
