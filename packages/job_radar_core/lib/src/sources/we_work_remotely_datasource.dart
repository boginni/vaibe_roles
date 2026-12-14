import 'package:dio/dio.dart';
import 'package:xml/xml.dart';

import '../entities/job_entity.dart';
import '../enums/job_source_enum.dart';
import '../params/search_jobs_params_entity.dart';
import '../models/we_work_remotely_job_model.dart';
import 'job_source_datasource.dart';

class WeWorkRemotelyDatasource extends JobSourceDatasource {
  const WeWorkRemotelyDatasource(this.dio);

  final Dio dio;

  @override
  JobSourceEnum get source => JobSourceEnum.weWorkRemotely;

  @override
  bool get listsOnlyNewest => true;

  @override
  Future<List<JobEntity>> search(SearchJobsParamsEntity params) async {
    final response = await dio.get<String>(
      'https://weworkremotely.com/remote-jobs.rss',
      options: Options(responseType: ResponseType.plain),
    );

    final document = XmlDocument.parse(response.data ?? '');

    return document
        .findAllElements('item')
        .map(WeWorkRemotelyJobModel.fromXml)
        .toList();
  }
}
