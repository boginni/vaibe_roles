import 'package:dio/dio.dart';

import '../dto/entities/job_entity.dart';
import '../dto/enums/job_source_enum.dart';
import '../dto/params/search_jobs_params_entity.dart';
import '../dto/models/github_vagas_job_model.dart';
import 'job_source_datasource.dart';

const defaultGithubVagasRepositories = [
  'frontendbr/vagas',
  'backend-br/vagas',
  'androiddevbr/vagas',
  'CocoaHeadsBrasil/vagas',
  'react-brasil/vagas',
  'qa-brasil/vagas',
];

class GithubVagasDatasource extends JobSourceDatasource {
  const GithubVagasDatasource(
    this.dio, {
    required this.token,
    this.repositories = defaultGithubVagasRepositories,
  });

  final Dio dio;
  final String token;
  final List<String> repositories;

  @override
  JobSourceEnum get source => JobSourceEnum.githubVagas;

  @override
  Future<List<JobEntity>> search(SearchJobsParamsEntity params) async {
    final query = [
      params.primaryKeyword,
      'is:issue',
      'is:open',
      ...repositories.map((e) => 'repo:$e'),
    ].join(' ');

    final response = await dio.get<Map<String, dynamic>>(
      'https://api.github.com/search/issues',
      queryParameters: {
        'q': query,
        'sort': 'created',
        'order': 'desc',
        'per_page': 50,
      },
      options: Options(
        headers: {
          'Accept': 'application/vnd.github+json',
          if (token.isNotEmpty) 'Authorization': 'Bearer $token',
        },
      ),
    );

    final items = response.data?['items'] as List? ?? const [];

    return items
        .whereType<Map<String, dynamic>>()
        .map(GithubVagasJobModel.fromJson)
        .toList();
  }
}
