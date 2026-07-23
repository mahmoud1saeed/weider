import 'dart:developer';
import 'dart:io';

import 'package:archive/archive_io.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';

import '../data/data_sources/file_data_source.dart';

class ImportService {
    Future<void> importZIPFile() async {
    ///* 1- picked zip file
    final zipFilePicked = await _pickZipFile();
    final tempDir = await getTemporaryDirectory();

    /// directory that extract zip file in it
    final extractDir = Directory('${tempDir.path}/import');

    if (zipFilePicked != null) {
      await compute(
        _extractZipInternal,
        ExtractData(zipFile: zipFilePicked, extractDir: extractDir),
      );

      /*
      extractDir => users.csv, images
      
       */
      /// add data exist in `extractDir` to database
      log('✅ Zip extracted successfully');
    } else {
      log('⚠️ User canceled file picking');
    }
  }

  ///* zip file picker
  Future<File?> _pickZipFile({String? dialogTitle}) async {
    final result = await FilePicker.platform.pickFiles(
      dialogTitle: dialogTitle ?? 'Choose ZIP file',
      type: FileType.custom,
      allowedExtensions: ['zip'],
    );

    if (result != null && result.files.single.path != null) {
      log("Zip file selected successfully");
      return File(result.files.single.path!);
    }
    return null;
  }

Future<void> _extractZipInternal(ExtractData data) async {
    if (!await data.zipFile.exists()) return;

    ///* 📂 directory of files

    ///* convert `file bytes` to `archive`
    final bytes = await data.zipFile.readAsBytes();

    /// archive that conatain folders and files
    final archive = ZipDecoder().decodeBytes(bytes);

    /// to be sure that this file is new
    if (await data.extractDir.exists()) {
      await data.extractDir.delete(recursive: true);
    }

    await data.extractDir.create(recursive: true);

    await _getExtractedFiles(data.extractDir, archive);

    log('✅ Extracted to: ${data.extractDir.path}');
  }


  ///* extractDir
  // import/
  // ├── users.csv
  // └── images
  //     ├── ali.jpg
  //     ├── sara.jpg
  //     └── ahmed.jpg

  /// extractedDir = path/import/
  /// after this method
  /// path will contain 'users.csv' and 'images'
  Future<void> _getExtractedFiles(Directory extractDir, Archive archive) async {
    for (final file in archive) {
      final filePath = '${extractDir.path}/${file.name}';

      if (file.isFile) {
        final outFile = File(filePath);

        /// convert path into files in folders
        /// images/mahmoud.png
        /// images/ahmed.jpg
        /// images/adam.jpeg
        /// to
        /// images
        ///   -> mahmoud.png
        ///   -> ahmed.jpg
        ///   -> adam.jpeg
        /// recursive => if folder not exist , create it
        await outFile.create(recursive: true);

        await outFile.writeAsBytes(file.content as List<int>, flush: true);
      } else {
        await Directory(filePath).create(recursive: true);
      }
    }
  }

}