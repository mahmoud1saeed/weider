import 'dart:io';

import 'package:hive_flutter/adapters.dart';
import 'package:weider/core/exceptions.dart';

import 'enums/app_error_code.dart';
import 'enums/error_source.dart';

class AppErrorModel {
  final AppErrorCode code;
  final ErrorSource source;

  final int? statusCode;
  final String? message;
  final Object? exception;

  AppErrorModel({
    required this.code,
    this.statusCode,
    required this.source,
    this.message,
    this.exception,
  });

  /// contain archive exception
  factory AppErrorModel.fromFormatException(FormatException res) {
    return AppErrorModel(
      code: AppErrorCode.invalidFormat,
      message: res.message,
      source: ErrorSource.parser,
      exception: res,
    );
  }

  factory AppErrorModel.fromfileSystemException(FileSystemException e) {
    return AppErrorModel(
      code: AppErrorCode.fileNotFound,
      message: e.message,
      source: ErrorSource.fileSystem,

      exception: e.path,
    );
  }
  factory AppErrorModel.fromCSVStructureException(CsvStructureException e) {
    return AppErrorModel(
      code: AppErrorCode.invalidFormat,
      message: e.message,
      source: ErrorSource.fileSystem,

      exception: e,
    );
  }
  factory AppErrorModel.fromFieldException(FieldException e) {
    return AppErrorModel(
      code: AppErrorCode.invalidFormat,
      message:
          "Error Comes From ${e.field}: Value = ${e.value} and cause ${e.cause}",
      source: ErrorSource.fileSystem,

      exception: e,
    );
  }

  factory AppErrorModel.fromHiveError(HiveError e) {
    return AppErrorModel(
      code: AppErrorCode.storage,
      message: e.message,
      source: ErrorSource.storage,

      exception: e,
    );
  }
  factory AppErrorModel.fromTypeError(TypeError e) {
    return AppErrorModel(
      code: AppErrorCode.invalidFormat,
      message: e.toString(),
      source: ErrorSource.parser,
      exception: e,
    );
  }
}
