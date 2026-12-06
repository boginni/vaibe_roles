import 'package:dio/dio.dart';
import 'package:job_radar_core/job_radar_core.dart';
import 'package:test/test.dart';
import 'package:mocktail/mocktail.dart';

import '../fixtures/fixture_reader.dart';

class MockDio extends Mock implements Dio {}

void main() {
  late MockDio dio;

  const greenhouse = CompanyBoardEntity(
    companyName: 'BTG Pactual',
    provider: CompanyBoardProviderEnum.greenhouse,
    slug: 'btgpactual',
  );
  const lever = CompanyBoardEntity(
    companyName: 'Gone',
    provider: CompanyBoardProviderEnum.lever,
    slug: 'gone',
  );

  setUp(() {
    dio = MockDio();
  });

  void stubGreenhouse() {
    when(
      () => dio.get<Map<String, dynamic>>(
        'https://boards-api.greenhouse.io/v1/boards/btgpactual/jobs',
        queryParameters: any(named: 'queryParameters'),
      ),
    ).thenAnswer(
      (_) async => Response(
        requestOptions: RequestOptions(),
        data: readJsonFixture('greenhouse.json') as Map<String, dynamic>,
      ),
    );
  }

  void stubLeverFailure() {
    when(
      () => dio.get<List<dynamic>>(
        'https://api.lever.co/v0/postings/gone',
        queryParameters: any(named: 'queryParameters'),
      ),
    ).thenThrow(DioException(requestOptions: RequestOptions()));
  }

  test(
    'given one dead board and one working board '
    'when search is called '
    'then returns the working board jobs',
    () async {
      stubGreenhouse();
      stubLeverFailure();

      final jobs = await CompanyBoardsDatasource(
        dio,
        boards: const [greenhouse, lever],
      ).search(const SearchJobsParamsEntity());

      expect(jobs, hasLength(1));
      expect(jobs.single.company, 'BTG Pactual');
    },
  );

  test(
    'given every board failing '
    'when search is called '
    'then throws',
    () async {
      stubLeverFailure();

      expect(
        () => CompanyBoardsDatasource(
          dio,
          boards: const [lever],
        ).search(const SearchJobsParamsEntity()),
        throwsA(isA<DioException>()),
      );
    },
  );
}
