import 'package:dio/dio.dart';

import '../dto/entities/job_entity.dart';
import '../dto/enums/job_source_enum.dart';
import '../dto/params/search_jobs_params_entity.dart';
import '../dto/models/himalayas_job_model.dart';
import 'job_source_datasource.dart';

class HimalayasDatasource extends JobSourceDatasource {
  const HimalayasDatasource(this.dio, {this.maxPages = 15});

  final Dio dio;
  final int maxPages;

  @override
  JobSourceEnum get source => JobSourceEnum.himalayas;

  @override
  Future<List<JobEntity>> search(SearchJobsParamsEntity params) async {
    final jobs = <String, JobEntity>{};

    for (var page = 1; page <= maxPages; page++) {
      final response = await dio.get<Map<String, dynamic>>(
        'https://himalayas.app/jobs/api/search',
        queryParameters: {'q': params.primaryKeyword, 'page': page},
      );

      final items = response.data?['jobs'] as List? ?? const [];
      final pageJobs = items.whereType<Map<String, dynamic>>().map(
        HimalayasJobModel.fromJson,
      );

      jobs.addAll({for (final job in pageJobs) job.id: job});

      final total = response.data?['totalCount'];
      final pageSize = response.data?['limit'];
      final hasMore =
          total is int && pageSize is int && page * pageSize < total;
      final isLastPage = items.isEmpty || hasMore == false;

      if (isLastPage) {
        break;
      }
    }

    return jobs.values.toList();
  }
}
