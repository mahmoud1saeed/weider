import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dio/dio.dart';
import 'package:weider/core/apis_helper/errors/api_error_model.dart';

class ApiErrorHandler {
  ///* return message suitable for exception type
  static AppErrorCode handleDioException(DioException e) {
      if (e.response != null) {
      return handleResponse(e.response!);
    }
    return switch (e.type) {
      DioExceptionType.connectionTimeout => AppErrorCode.timeout,
      DioExceptionType.sendTimeout => AppErrorCode.timeout,
      DioExceptionType.receiveTimeout => AppErrorCode.timeout,
      DioExceptionType.badResponse => AppErrorCode.unknown,
      DioExceptionType.cancel => AppErrorCode.unknown,
      DioExceptionType.connectionError => AppErrorCode.network,
      DioExceptionType.badCertificate => AppErrorCode.validation,
      DioExceptionType.unknown => AppErrorCode.unknown,
      DioExceptionType.transformTimeout => throw UnimplementedError(),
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

  static AppErrorCode handleFirebaseException(FirebaseException e) {
    return switch (e.code) {
      'permission-denied' => AppErrorCode.forbidden,
      'unauthenticated' => AppErrorCode.unauthorized,
      'not-found' => AppErrorCode.notFound,
      'invalid-argument' => AppErrorCode.validation,
      'unavailable' => AppErrorCode.network,
      'deadline-exceeded' => AppErrorCode.timeout,
      'aborted' => AppErrorCode.server,
      'resource-exhausted' => AppErrorCode.server,
      'failed-precondition' => AppErrorCode.validation,
      _ => AppErrorCode.unknown,
    };
  }
}
