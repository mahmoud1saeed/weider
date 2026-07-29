import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dio/dio.dart';

import 'api_error_handler.dart';

enum AppErrorCode {
  // Network
  network,
  timeout,
  unauthorized,
  forbidden,
  notFound,
  validation,
  server,
  cancelled,

  // Local
  fileNotFound,
  fileAccessDenied,
  invalidFile,
  storage,

  // Parsing
  invalidFormat,

  unknown,
}

enum ErrorSource { network, firebase, fileSystem, archive, parser, unknown }

class AppErrorModel {
  final AppErrorCode code;
  final ErrorSource source;

  final int? statusCode;
  final String? message;
  final Object? exception;

  AppErrorModel({required this.code, this.statusCode, required this.source, this.message, this.exception});

  factory AppErrorModel.fromDioException(DioException e) {
    return AppErrorModel(
      code: ApiErrorHandler.handleDioException(e),
      statusCode: e.response?.statusCode, source: ErrorSource.network,
    );
  }

  factory AppErrorModel.fromResponse(Response res) {
    return AppErrorModel(
      code: ApiErrorHandler.handleResponse(res),
      statusCode: res.statusCode,
      source: ErrorSource.network,
      message: res.statusMessage,
exception: res
    );
  }
  /// contain archive exception
  factory AppErrorModel.fromFormatException(FormatException res) {
    return AppErrorModel(
      code: AppErrorCode.unknown,
      message: res.message,
      source: ErrorSource.parser,
      exception: res
    );
  }
  factory AppErrorModel.fromFirebaseException(FirebaseException e) {
    return AppErrorModel(
      code: ApiErrorHandler.handleFirebaseException(e),
      message: e.message,
      source: ErrorSource.firebase,
      exception: e
    );
  }
 
  factory AppErrorModel.fromfileSystemException(FileSystemException e) {
    return AppErrorModel(
      code: AppErrorCode.fileNotFound,
      message: e.message,
      source: ErrorSource.fileSystem,

      exception: e.path
    );
  }
}
