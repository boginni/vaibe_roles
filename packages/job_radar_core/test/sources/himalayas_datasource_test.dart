import 'package:dio/dio.dart';
import 'package:job_radar_core/job_radar_core.dart';
import 'package:mocktail/mocktail.dart';
import 'package:test/test.dart';

import '../fixtures/fixture_reader.dart';

class MockDio extends Mock implements Dio {}

void main() {
  test(
    'given a search with more than one page '
    'when search is called '
    'then reads every page and stops at the last one',
    () async {
      final dio = MockDio();
      final fixture = readJsonFixture('himalayas.json') as Map<String, dynamic>;
      final item = (fixture['jobs'] as List).first as Map<String, dynamic>;
      final pages = <Object?>[];

      when(
        () => dio.get<Map<String, dynamic>>(
          any(),
          queryParameters: any(named: 'queryParameters'),
        ),
      ).thenAnswer((invocation) async {
        final query =
            invocation.namedArguments[#queryParameters] as Map<String, dynamic>;
        pages.add(query['page']);

        return Response(
          requestOptions: RequestOptions(),
          data: {
            'limit': 1,
            'totalCount': 3,
            'jobs': [
              {...item, 'guid': 'job-${query['page']}'},
            ],
          },
        );
      });

      final jobs = await HimalayasDatasource(
        dio,
      ).search(const SearchJobsParamsEntity());

      expect(pages, [1, 2, 3]);
      expect(jobs, hasLength(3));
    },
  );
}
