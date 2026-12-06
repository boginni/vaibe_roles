import 'package:dio/dio.dart';

import 'dio_failure_handling_interceptor.dart';

Dio createJobRadarDio() {
  final dio = Dio(
    BaseOptions(
      headers: {'User-Agent': 'vaibe-roles-job-radar/1.0'},
    ),
  );

  dio.interceptors.add(DioFailureHandlingInterceptor());

  return dio;
}
