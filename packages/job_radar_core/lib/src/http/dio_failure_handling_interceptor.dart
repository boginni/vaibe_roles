import 'package:dio/dio.dart';

import 'data_failures.dart';

class DioFailureHandlingInterceptor extends Interceptor {
  DioFailureHandlingInterceptor({
    this.connectTimeout = const Duration(seconds: 10),
    this.receiveTimeout = const Duration(seconds: 25),
  });

  final Duration connectTimeout;
  final Duration receiveTimeout;

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    super.onRequest(
      options.copyWith(
        connectTimeout: connectTimeout,
        receiveTimeout: receiveTimeout,
        sendTimeout: connectTimeout,
      ),
      handler,
    );
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    final timeout = [
      DioExceptionType.connectionTimeout,
      DioExceptionType.sendTimeout,
      DioExceptionType.receiveTimeout,
    ];

    if (timeout.contains(err.type)) {
      return handler.next(
        DioTimeoutFailure(
          requestOptions: err.requestOptions,
          response: err.response,
          stackTrace: err.stackTrace,
        ),
      );
    }

    handler.next(
      DioClientServerFailure(
        requestOptions: err.requestOptions,
        response: err.response,
        stackTrace: err.stackTrace,
      ),
    );
  }
}
