import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dio/dio.dart';
import 'package:weider/core/exceptions.dart';

import 'api_error_handler.dart';
import 'enums/app_error_code.dart';
import 'enums/error_source.dart';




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
      code: AppErrorCode.invalidFormat,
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
  factory AppErrorModel.fromCSVStructureException(CsvStructureException e) {
    return AppErrorModel(
      code: AppErrorCode.invalidFormat,
      message: e.message,
      source: ErrorSource.fileSystem,

      exception: e
    );
  }
  factory AppErrorModel.fromFieldException(FieldException e) {
    return AppErrorModel(
      code: AppErrorCode.invalidFormat,
      message: "Error Comes From ${e.field}: Value = ${e.value} and cause ${e.cause}",
      source: ErrorSource.fileSystem,

      exception: e
    );
  }

}
