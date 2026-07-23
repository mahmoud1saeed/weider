import 'package:dio/dio.dart';
import 'package:weider/core/apis_helper/errors/api_error_model.dart';

class ApiErrorHandler {
  ///* return message suitable for exception type
  static AppErrorCode handleDioException(DioException e) {
    return switch (e.type) {
      DioExceptionType.connectionTimeout => AppErrorCode.timeout,
      DioExceptionType.sendTimeout => AppErrorCode.timeout,
      DioExceptionType.receiveTimeout => AppErrorCode.timeout,
      DioExceptionType.badResponse => AppErrorCode.unknown,
      DioExceptionType.cancel => AppErrorCode.unknown,
      DioExceptionType.connectionError => AppErrorCode.network,
      DioExceptionType.badCertificate => AppErrorCode.validation,
      DioExceptionType.unknown => AppErrorCode.unknown,
    };
  }
  static AppErrorCode handleResponse(Response response) {
    return switch (response.statusCode) {
      400 => AppErrorCode.validation,
      401 => AppErrorCode.unauthorized,
      403 => AppErrorCode.forbidden,
      404 => AppErrorCode.notFound,
      500 => AppErrorCode.server,
      _ => AppErrorCode.unknown,
    };
  }

}
