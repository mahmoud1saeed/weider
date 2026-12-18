import 'dart:developer';
import 'dart:io';

import 'package:archive/archive_io.dart';
import 'package:path/path.dart' as p;
import 'package:weider/core/constants/files_name.dart';
import 'package:weider/core/dtos/extract_data.dart';
import 'package:weider/core/dtos/zip_data.dart';
import 'package:weider/core/exceptions.dart';

class ZipService {
  /// export service
  static Future<void> createZip(ZipData zipData) async {
    final stopwatch = Stopwatch()..start();

    final encoder = ZipFileEncoder();
    try {
      encoder.create(zipData.zipPath);
      // users.csv
      final csvFile = File(
        p.join(zipData.sourceDirectory.path, FilesName.csvUsersFile),
      );

      if (await csvFile.exists()) {
        await encoder.addFile(csvFile, FilesName.csvUsersFile, 6);
      }

      /// imagesDirectory = document/images/
      final imagesDir = zipData.imagesDirectory;

      if (await imagesDir.exists()) {
        await encoder.addDirectory(
          imagesDir,
          includeDirName: true,
          level: 0,
          followLinks: false,
        );
      }
      stopwatch.stop();

      log(
        '✅ Zip created successfully: '
        '${zipData.zipPath} '
        'in ${stopwatch.elapsedMilliseconds} ms',
      );
    } on Exception catch (e, s) {
      Error.throwWithStackTrace(e.toAppException(), s);
    } finally {
      await encoder.close();
    }
  }

  static Future<void> extractZip(ExtractData data) async {
    final stopwatch = Stopwatch()..start();

    if (!await data.zipFile.exists()) return;

    try {
      final inputStream = InputFileStream(data.zipFile.path);

      try {
        final archive = ZipDecoder().decodeStream(inputStream);

        await extractArchiveToDisk(archive, data.extractDir.path);
      } finally {
        stopwatch.stop();

        inputStream.close();

        log(
          '📦 ZIP extraction completed in '
          '${stopwatch.elapsedMilliseconds} ms',
        );

        inputStream.close();
      }
    } on Exception catch (e, s) {
      Error.throwWithStackTrace(e.toAppException(), s);
    }
  }

  // static Future<void> _getExtractedFiles(
  //   Directory extractDir,
  //   Archive archive,
  // ) async {
  //   for (final file in archive) {
  //     final filePath = p.join(extractDir.path, file.name);

  //     /// if(archive is users.csv || images files in images folder)
  //     if (file.isFile) {
  //       final outFile = File(filePath);

  //       /// from
  //       /// images/mahmoud.png
  //       /// to
  //       /// images
  //       ///   -> mahmoud.png
  //       /// recursive => if folder not exist , create it
  //       await outFile.create(recursive: true);

  //       await outFile.writeAsBytes(file.content as List<int>);
  //     }
  //     /// if (archive is images folder)
  //     else {
  //       await Directory(filePath).create(recursive: true);
  //     }
  //   }
  // }
}
