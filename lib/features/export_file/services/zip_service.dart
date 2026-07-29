import 'dart:developer';
import 'dart:io';

import 'package:archive/archive_io.dart';
import 'package:path/path.dart' as p;
import 'package:weider/core/constants/files_name.dart';
import 'package:weider/core/dtos/extract_data.dart';
import 'package:weider/core/dtos/zip_data.dart';
import 'package:weider/core/exceptions.dart';
import 'package:weider/core/managers/image_manager.dart';

class ZipService {
  /// export service
  static Future<void> createZip(ZipData zipData) async {
    final encoder = ZipFileEncoder()..create(zipData.zipPath);
    try {
      // users.csv
      final csvFile = File(
        p.join(zipData.sourceDirectory.path, FilesName.csvUsersFile),
      );

      if (await csvFile.exists()) {
        await encoder.addFile(csvFile, FilesName.csvUsersFile);
      }

      // temp/export/images/
      final imagesDir = Directory(
        p.join(zipData.sourceDirectory.path, ImageManager.imagesFolder),
      );

      if (await imagesDir.exists()) {
        await encoder.addDirectory(imagesDir);
      }
    } on Exception catch (e, s) {
      Error.throwWithStackTrace(e.toAppException(), s) ;
    } finally {
      await encoder.close();
    }

    log('✅ Zip created successfully: ${zipData.zipPath}');
  }

  static Future<void> extractZip(ExtractData data) async {
    if (!await data.zipFile.exists()) return;

    try {
      ///* convert `file bytes` to `archive`
      final bytes = await data.zipFile.readAsBytes();

      /// archive that conatain folders and files
      final archive = ZipDecoder().decodeBytes(bytes);

      /// temp/import/
      ///   users.csv
      ///   images/
      await _getExtractedFiles(data.extractDir, archive);
    } on Exception catch (e, s) {
      Error.throwWithStackTrace(e.toAppException(), s);
    }
  }

  static Future<void> _getExtractedFiles(
    Directory extractDir,
    Archive archive,
  ) async {
    for (final file in archive) {
      final filePath = p.join(extractDir.path, file.name);

      /// if(archive is users.csv || images files in images folder)
      if (file.isFile) {
        final outFile = File(filePath);

        /// from
        /// images/mahmoud.png
        /// to
        /// images
        ///   -> mahmoud.png
        /// recursive => if folder not exist , create it
        await outFile.create(recursive: true);

        await outFile.writeAsBytes(file.content as List<int>, flush: true);
      }
      /// if (archive is images folder)
      else {
        await Directory(filePath).create(recursive: true);
      }
    }
  }
}
