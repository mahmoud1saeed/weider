import 'package:dio/dio.dart';
import 'package:google_sign_in/google_sign_in.dart';

import 'enums/app_error_code.dart';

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
      
      DioExceptionType.transformTimeout => AppErrorCode.timeout,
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

  static AppErrorCode handleFirebaseException(String firebaseExceptionCode) {
    return switch (firebaseExceptionCode) {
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
  static AppErrorCode handleGoogleSignInExceptionCode(GoogleSignInException e) {
    return switch (e.code) {
      GoogleSignInExceptionCode.canceled => AppErrorCode.cancelled,
      GoogleSignInExceptionCode.interrupted  => AppErrorCode.forbidden,
      GoogleSignInExceptionCode.userMismatch  => AppErrorCode.unauthorized,
      GoogleSignInExceptionCode .uiUnavailable => AppErrorCode.network,
      GoogleSignInExceptionCode .clientConfigurationError => AppErrorCode.clientConfigurationError,
      GoogleSignInExceptionCode.providerConfigurationError => AppErrorCode.serverConfigurationError,
      _ => AppErrorCode.unknown,
    };
  }
}
