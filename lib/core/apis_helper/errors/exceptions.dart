import 'package:dio/dio.dart';

import 'app_error_model.dart';
import 'enums/app_error_code.dart';

class AppException implements Exception {
  final AppErrorModel error;
  final AppErrorCode code;

  AppException(this.error, {required this.code});

  @override
  String toString() => error.code.name;
}

///- DIO ERROR MAPPER
/// -------------------------
extension DioExceptionExtension on DioException {
  AppException toAppException() {
    final error = AppErrorModel.fromDioException(this);
    AppErrorCode code;
    if (type == DioExceptionType.connectionTimeout ||
        type == DioExceptionType.sendTimeout ||
        type == DioExceptionType.receiveTimeout) {
      code = AppErrorCode.network;
    }

    if (type == DioExceptionType.connectionError) {
            // code = AppErrorCode.;

    }

    final statusCode = response?.statusCode;

    switch (statusCode) {
      case 400:
              code = AppErrorCode.unknown;

      case 401:
              code = AppErrorCode.unauthorized;
      case 403:
      code = AppErrorCode.forbidden;
      case 404:
      code = AppErrorCode.notFound;
      default:
        code = AppErrorCode.server;
    }

    return AppException(error, code:code );
  }
}
