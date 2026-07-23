import 'dart:io';

import 'package:weider/core/extension/extension_on_date_time.dart';
import 'package:weider/features/export_file/services/export_service.dart';
import 'package:weider/features/export_file/services/import_service.dart';
import 'package:weider/features/user/data/data_sources/user_data_source.dart';
import 'package:weider/features/user/data/models/user_model/user_model.dart';


class ZipData {
  final String zipPath;
  final File csvFile;
  final List<String?> userImages;

  const ZipData({
    required this.zipPath,
    required this.csvFile,
    required this.userImages,
  });
}

class ExtractData {
  final File zipFile;

  final Directory extractDir;

  ExtractData({required this.zipFile, required this.extractDir});
}

class FilesName {
  FilesName._();
  static const String csvUsersFile = '/users.csv';
  static String get zipFile =>
      '/users_export_${DateTime.now().toFullYearMonthDay}.zip';
}

class FileDataSource {
  // final UserLocalDataSource _userLocalDataSource;

  // FileDataSource({required UserLocalDataSource userLocalDataSource})
  // : _userLocalDataSource = userLocalDataSource;

  final ExportService _exportService;
  final ImportService _importService;

  FileDataSource({
    required ExportService exportService,
    required ImportService importService, required UserLocalDataSource userLocalDataSource,
  }) : _importService = importService,
       _exportService = exportService;

  Future<void> exportUsers({required List<UserModel> users}) async {
    await _exportService.exportZIPFile(users: users);
  }

  Future<void> importUsers() async {
    await _importService.importZIPFile();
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
