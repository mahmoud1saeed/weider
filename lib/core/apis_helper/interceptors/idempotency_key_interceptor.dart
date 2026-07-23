import 'package:dio/dio.dart';

import '../api_constants.dart';

class IdempotencyInterceptor extends InterceptorsWrapper {
  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    final key = options.extra[ApiConstants.idempotencyKey];

    if (key != null) {
      options.headers[ApiConstants.idempotencyKey] = key;
    }

    handler.next(options);
  }
}
