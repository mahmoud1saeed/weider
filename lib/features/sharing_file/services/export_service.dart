import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:weider/core/constants/files_name.dart';
import 'package:weider/core/dtos/zip_data.dart';
import 'package:weider/core/helpers/app_logger.dart';
import 'package:weider/features/sharing_file/services/csv_service.dart';
import 'package:weider/features/sharing_file/services/share_service.dart';

import '../../../core/exceptions.dart';
import '../../../core/managers/image_manager.dart';
import '../../user/data/models/user_model/user_model.dart';
import 'zip_service.dart';

class ExportService {
  final ShareService _shareService;
  final CsvService _csvService;
  ExportService({
    required ShareService shareService,
    required ZipService zipService,
    required CsvService csvService,
  }) : _csvService = csvService,
       _shareService = shareService;

  /// return `temp/export/`
  static Future<Directory> get tempexportDirectory async {
    final tempDir = await getTemporaryDirectory();

    final tempExportDirectory = Directory(
      p.join(tempDir.path, FilesName.exportFolder),
    );

    if (await tempExportDirectory.exists()) {
      await tempExportDirectory.delete(recursive: true);
    }
    await tempExportDirectory.create(recursive: true);

    return tempExportDirectory;
  }

  ///* export csv file with images
  Future<String> exportZIPFile({required List<UserModel> users}) async {
    /// temp/export/
    final exportDir = await tempexportDirectory;

    /// temp/
    final tempDir = await getTemporaryDirectory();

    /// `temp/export/users.csv`
    final csvPath = p.join(exportDir.path, FilesName.csvUsersFile);

    /// `temp/users_export_26-03-2026.zip`
    final zipPath = p.join(tempDir.path, FilesName.zipFile);
    try {
      ///* 1- add Content to csv file
      await _csvService.addFileContent(csvPath, users);

      ///* get users images
      ///- return `temp/export/images`
      // await ImageManager.exportImages(
      //   imageNames: users.map((e) => e.imageName).whereType<String>(),
      //   destination: exportDir,
      // );

      ///* 2- archive file and images in zip file
      await compute(
        ZipService.createZip,

        /// exportDir = temp/export/
        /// imagesDirectory = document/images/
        ZipData(
          zipPath: zipPath,
          sourceDirectory: exportDir,
          imagesDirectory: ImageManager.imagesDirectory,
        ),
      );
    } on AppException catch (_) {
      rethrow;
    } on Exception catch (e, s) {
      Error.throwWithStackTrace(e.toAppException(), s);
    } finally {
      final csvFile = File(csvPath);

      if (await csvFile.exists()) {
        await csvFile.delete();
      }
    }

    AppLogger.log(
      message: "Remove csv file successfully",
      action: LogAction.success,
    );

    return zipPath;

    ///* 3- share zip file across platforms
  }

  Future<bool?> shareZipFile(String zipPath) async {
    return await _shareService.shareFile(zipPath);
  }
}
