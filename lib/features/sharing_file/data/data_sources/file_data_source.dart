import 'dart:io';

import 'package:weider/core/constants/typedefs/type_defs.dart';
import 'package:weider/core/exceptions.dart';
import 'package:weider/core/helpers/import_result.dart';

import 'package:weider/features/user/data/models/user_model/user_model.dart';

import '../../services/export_service.dart';
import '../../services/import_service.dart';

class FileDataSource {
  final ExportService _exportService;
  final ImportService _importService;

  FileDataSource({
    required ExportService exportService,
    required ImportService importService,
  }) : _importService = importService,
       _exportService = exportService;

  Future<AppResult> exportZipFile({required List<UserModel> users}) async {
    try {
      final zipPath = await _exportService.exportZIPFile(users: users);
      final shared = await _exportService.shareZipFile(zipPath);

      return shared ?? false ? Success() : Cancelled();
    } on AppException catch (e) {
      return Failed(exception: e.error);
    } on Object catch (e) {
      return Failed(exception: e.toAppException().error);
    }
  }

  Future<AppResult> importZipFile({
    String? sharedFilePath,
    required OnProgress onprogress,
  }) async {
    try {
      if (sharedFilePath != null) {
        await _importService.importZIPFile(
          onprogress: onprogress,
          zipFilePicked: File(sharedFilePath),
        );
        return Success();
      } else {
        final filePicked = await _importService.pickZipFile();
        if (filePicked == null) {
          return Cancelled();
        }
        await _importService.importZIPFile(
          onprogress: onprogress,
          zipFilePicked: filePicked,
        );
        return Success();
      }
    } on AppException catch (e) {
      return Failed(exception: e.error);
    } on Object catch (e) {
      return Failed(exception: e.toAppException().error);
    }
  }

  /// استيراد ملف ZIP وفك الضغط
  /// * CSV

  /// ضغط الصور (قبل إضافتها للأرشيف)
  // static Future<String> _compressImage(Map<String, dynamic> data) async {
  //   final dir = data['dir'];
  //   final file = data['file'];
  //   // final targetPath =
  //   //     '${dir.path}/${DateTime.now().millisecondsSinceEpoch}.jpg';
  //   final targetPath = '$dir ${file.uri.pathSegments.last}';
  //   final XFile? compressed = await FlutterImageCompress.compressAndGetFile(
  //     file.absolute.path,
  //     targetPath,
  //     quality: 70, // جودة الصورة بعد الضغط
  //   );

  //   if (compressed != null) {
  //     return compressed.path;
  //   }
  //   return file.path;
  // }
}

/// ---------------------------------------------------------------------
