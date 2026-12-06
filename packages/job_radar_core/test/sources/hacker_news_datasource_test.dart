import 'package:dio/dio.dart';
import 'package:job_radar_core/job_radar_core.dart';
import 'package:test/test.dart';
import 'package:mocktail/mocktail.dart';

import '../fixtures/fixture_reader.dart';

class MockDio extends Mock implements Dio {}

void main() {
  late MockDio dio;
  late HackerNewsDatasource datasource;

  setUp(() {
    dio = MockDio();
    datasource = HackerNewsDatasource(dio);
  });

  Response<Map<String, dynamic>> response(String fixture) {
    return Response(
      requestOptions: RequestOptions(),
      data: readJsonFixture(fixture) as Map<String, dynamic>,
    );
  }

  test(
    'given the latest whoishiring stories '
    'when search is called '
    'then searches comments of the newest "Who is hiring?" thread only',
    () async {
      when(
        () => dio.get<Map<String, dynamic>>(
          'https://hn.algolia.com/api/v1/search_by_date',
          queryParameters: any(named: 'queryParameters'),
        ),
      ).thenAnswer((_) async => response('hacker_news_stories.json'));
      when(
        () => dio.get<Map<String, dynamic>>(
          'https://hn.algolia.com/api/v1/search',
          queryParameters: any(named: 'queryParameters'),
        ),
      ).thenAnswer((_) async => response('hacker_news_comments.json'));

      final jobs = await datasource.search(const SearchJobsParamsEntity());

      expect(jobs, hasLength(1));
      final captured =
          verify(
                () => dio.get<Map<String, dynamic>>(
                  'https://hn.algolia.com/api/v1/search',
                  queryParameters: captureAny(named: 'queryParameters'),
                ),
              ).captured.single
              as Map<String, dynamic>;
      expect(captured['tags'], 'comment,story_50716606');
      expect(captured['query'], 'flutter');
    },
  );
}
