import 'package:dio/dio.dart';
import 'api_error_handler.dart';

enum AppErrorCode {
  network,
  timeout,
  unauthorized,
  forbidden,
  notFound,
  validation,
  server,
  unknown,
}

class ApiErrorModel {
  final AppErrorCode code;
  final int? statusCode;
  final String? details;

  ApiErrorModel({required this.code, this.statusCode, this.details});

  factory ApiErrorModel.fromDioException(DioException e) {
    return ApiErrorModel(
      code:ApiErrorHandler.handleDioException(e),
      statusCode: e.response?.statusCode,
    );
  }

  factory ApiErrorModel.fromResponse(Response res) {
    return ApiErrorModel(
      code: ApiErrorHandler.handleResponse(res),
      statusCode: res.statusCode,
      details: res.statusMessage,
    );
  }
}



