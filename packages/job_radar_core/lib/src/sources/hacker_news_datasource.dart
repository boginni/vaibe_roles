import 'package:dio/dio.dart';

import '../dto/entities/job_entity.dart';
import '../dto/enums/job_source_enum.dart';
import '../dto/params/search_jobs_params_entity.dart';
import '../dto/models/hacker_news_job_model.dart';
import 'job_source_datasource.dart';

class HackerNewsDatasource extends JobSourceDatasource {
  const HackerNewsDatasource(this.dio);

  final Dio dio;

  @override
  JobSourceEnum get source => JobSourceEnum.hackerNews;

  @override
  Future<List<JobEntity>> search(SearchJobsParamsEntity params) async {
    final stories = await dio.get<Map<String, dynamic>>(
      'https://hn.algolia.com/api/v1/search_by_date',
      queryParameters: {
        'tags': 'story,author_whoishiring',
        'hitsPerPage': 5,
      },
    );

    final hits = stories.data?['hits'] as List? ?? const [];
    final thread = hits.whereType<Map<String, dynamic>>().where(
      (story) => '${story['title']}'.toLowerCase().contains('who is hiring'),
    );

    if (thread.isEmpty) {
      return const [];
    }

    final comments = await dio.get<Map<String, dynamic>>(
      'https://hn.algolia.com/api/v1/search',
      queryParameters: {
        'query': params.primaryKeyword,
        'tags': 'comment,story_${thread.first['objectID']}',
        'hitsPerPage': 100,
      },
    );

    final jobs = comments.data?['hits'] as List? ?? const [];

    return jobs
        .whereType<Map<String, dynamic>>()
        .map(HackerNewsJobModel.fromJson)
        .toList();
  }
}
