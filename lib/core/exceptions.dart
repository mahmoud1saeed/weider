import 'dart:io';

import 'package:dio/dio.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'apis_helper/errors/app_error_model.dart';
import 'apis_helper/errors/enums/app_error_code.dart';
import 'apis_helper/errors/enums/error_source.dart';

class AppException implements Exception {
  final AppErrorModel error;

  AppException(this.error);

  @override
  String toString() => error.code.name;

  factory AppException.fromMessage(String message) {
    return AppException(
      AppErrorModel(
        code: AppErrorCode.unknown,
        message: message,
        source: ErrorSource.unknown,
      ),
    );
  }
}

class CloudinaryException implements Exception {
  final String message;
  final int? statusCode;

  CloudinaryException(this.message, this.statusCode);
}
class FirestoreException implements Exception {
  final String message;
  final String code;

  FirestoreException(this.message, this.code);
}

class CsvStructureException implements Exception {
  final String message;

  CsvStructureException(this.message);
}

class FieldException implements Exception {
  final String field;
  final dynamic value;
  final Object cause;

  FieldException({
    required this.field,
    required this.value,
    required this.cause,
  });
}

extension ErrorExtension on Object {
  AppException toAppException() {
    final error = switch (this) {
      HiveError hive => AppErrorModel.fromHiveError(hive),
      TypeError type => AppErrorModel.fromTypeError(type),

      DioException d => AppErrorModel.fromDioException(d),
      FirebaseException fb => AppErrorModel.fromFirebaseException(fb),
      CsvStructureException csvSt => AppErrorModel.fromCSVStructureException(
        csvSt,
      ),
      FieldException fi => AppErrorModel.fromFieldException(fi),
      FormatException f => AppErrorModel.fromFormatException(f),
      FileSystemException fs => AppErrorModel.fromfileSystemException(fs),
      GoogleSignInException goo => AppErrorModel.fromGoogleSignInException(goo),
      CloudinaryException cl => AppErrorModel.fromCloudinaryException(cl),
      _ => AppErrorModel(
        code: AppErrorCode.unknown,
        source: ErrorSource.unknown,
      ),
    };
    return AppException(error);
  }
}
