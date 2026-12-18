import 'dart:io';

import 'package:dio/dio.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:hive_flutter/adapters.dart';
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
  factory AppErrorModel.fromFirebaseAuthException(FirebaseAuthException e) {
    return AppErrorModel(
      code: ApiErrorHandler.handleFirebaseException(e.code),
      message: e.message,
      source: ErrorSource.firebase,
      exception: e
    );
  }
  factory AppErrorModel.fromFireStoreException(FirestoreException e) {
    return AppErrorModel(
      code: ApiErrorHandler.handleFirebaseException(e.code),
      message: e.message,
      source: ErrorSource.firebase,
      exception: e
    );
  }
  factory AppErrorModel.fromFirebaseException(FirebaseException e) {
    return AppErrorModel(
      code: ApiErrorHandler.handleFirebaseException(e.code),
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
  factory AppErrorModel.fromGoogleSignInException(GoogleSignInException e) {
    return AppErrorModel(
      code:  ApiErrorHandler.handleGoogleSignInExceptionCode(e),
      message: e.description,
      source: ErrorSource.firebase,

      exception: e.details
    );
  }
  factory AppErrorModel.fromCloudinaryException(
    CloudinaryException e) {
    return AppErrorModel(
      code:  AppErrorCode.unknown,
      message: e.message,
      source: ErrorSource.cloudinary,

      exception: e
    );
  }



  factory AppErrorModel.fromHiveError(HiveError e) {
    return AppErrorModel(
      code: AppErrorCode.storage,
      message: e.message,
      source: ErrorSource.storage,

      exception: e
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
