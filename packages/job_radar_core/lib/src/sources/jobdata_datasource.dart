import 'package:dio/dio.dart';

import '../dto/entities/job_entity.dart';
import '../dto/enums/job_source_enum.dart';
import '../dto/models/jobdata_job_model.dart';
import '../dto/params/search_jobs_params_entity.dart';
import 'job_source_datasource.dart';

/// A source for jobdata, asking twice: worldwide and in [countryCode].
///
/// QUIRK: without a key the API answers about 10 requests an hour and no
/// second page, so this asks for the newest jobs worldwide and in one country.
class JobdataDatasource extends JobSourceDatasource {
  const JobdataDatasource(this.dio, {this.countryCode = 'BR'});

  final Dio dio;
  final String countryCode;

  @override
  JobSourceEnum get source => JobSourceEnum.jobdata;

  @override
  bool get listsOnlyNewest => true;

  @override
  Future<List<JobEntity>> search(SearchJobsParamsEntity params) async {
    final newest = await _fetchNewest({'title': params.primaryKeyword});
    final inCountry = await _fetchNewest({
      'title': params.primaryKeyword,
      'country_code': countryCode,
    });

    return {
      for (final job in [...newest, ...inCountry]) job.id: job,
    }.values.toList();
  }

  Future<List<JobEntity>> _fetchNewest(Map<String, String> query) async {
    final response = await dio.get<Map<String, dynamic>>(
      'https://jobdataapi.com/api/jobs/',
      queryParameters: query,
    );

    final jobs = response.data?['results'] as List? ?? const [];

    return jobs
        .whereType<Map<String, dynamic>>()
        .map(JobdataJobModel.fromJson)
        .toList();
  }
}
