import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dio/dio.dart';

import 'apis_helper/errors/api_error_model.dart';

class AppException implements Exception {
  final AppErrorModel error;

  AppException(this.error);

  @override
  String toString() => error.code.name;

  factory AppException.fromMessage(String message) {
    return AppException(
      AppErrorModel(code: AppErrorCode.unknown, message: message, source: ErrorSource.unknown),
    );
  }
}

class CsvStructureException implements Exception {
  final String message;

  CsvStructureException(this.message);
}

class CsvFieldException implements Exception {
  final int rowNumber;
  final String field;
  final dynamic value;
  final Object cause;

  CsvFieldException({
    required this.rowNumber,
    required this.field,
    required this.value,
    required this.cause,
  });
}
/// Exceptions mapper
/// -------------------------
extension ExceptionExtension on Exception {
  AppException toAppException() {
    final error = switch (this) {
      DioException d => AppErrorModel.fromDioException(d),
      FirebaseException fb => AppErrorModel.fromFirebaseException(fb),
      FormatException f => AppErrorModel.fromFormatException(f),
      FileSystemException fs => AppErrorModel.fromfileSystemException(fs),
      _ => AppErrorModel(code: AppErrorCode.unknown, source: ErrorSource.unknown, ),
    };
    return AppException(error);
  }
}
