import 'dart:developer';
import 'dart:io';

import 'package:archive/archive_io.dart';
import 'package:path/path.dart' as p;
import 'package:weider/core/constants/files_name.dart';
import 'package:weider/core/dtos/extract_data.dart';
import 'package:weider/core/dtos/zip_data.dart';
import 'package:weider/core/exceptions.dart';

class ZipService {
  static const String _backupManifestFile = 'backup.json';
  static const int _deflateLevel = 6;
  static const Set<String> _storedExtensions = <String>{
    '.jpg',
    '.jpeg',
    '.png',
    '.webp',
    '.heic',
  };

  /// Creates a zip archive using disk-streaming [ZipFileEncoder].
  /// Run inside `compute()` to avoid blocking the UI isolate.
  static Future<void> createZip(ZipData zipData) async {
    final stopwatch = Stopwatch()..start();
    final encoder = ZipFileEncoder();
    try {
      encoder.create(zipData.zipPath);

      await _addIfExists(
        encoder,
        File(p.join(zipData.sourceDirectory.path, FilesName.csvUsersFile)),
        FilesName.csvUsersFile,
        _deflateLevel,
      );
      await _addIfExists(
        encoder,
        File(p.join(zipData.sourceDirectory.path, _backupManifestFile)),
        _backupManifestFile,
        _deflateLevel,
      );

      final allowed = zipData.allowedImageNames;
      final includeImages = allowed == null || allowed.isNotEmpty;
      if (includeImages && await zipData.imagesDirectory.exists()) {
        await _addImagesDirectory(encoder, zipData.imagesDirectory, allowed);
      }

      stopwatch.stop();
      log(
        'Zip created: ${zipData.zipPath} in ${stopwatch.elapsedMilliseconds} ms',
      );
    } on Exception catch (e, s) {
      Error.throwWithStackTrace(e.toAppException(), s);
    } finally {
      await encoder.close();
    }
  }

  static Future<void> _addIfExists(
    ZipFileEncoder encoder,
    File file,
    String archiveName,
    int level,
  ) async {
    if (await file.exists()) {
      await encoder.addFile(file, archiveName, level);
    }
  }

  static Future<void> _addImagesDirectory(
    ZipFileEncoder encoder,
    Directory imagesDir,
    Set<String>? allowedImageNames,
  ) async {
    final dirName = p.basename(imagesDir.path);
    final listing = imagesDir.list(recursive: true, followLinks: false);
    await for (final entity in listing) {
      if (entity is! File) continue;
      final baseName = p.basename(entity.path);
      if (allowedImageNames != null && !allowedImageNames.contains(baseName)) {
        continue;
      }
      final relPath = p.posix.fromUri(
        p.toUri(p.relative(entity.path, from: imagesDir.path)),
      );
      final ext = p.extension(entity.path).toLowerCase();
      final level = _storedExtensions.contains(ext)
          ? ZipFileEncoder.store
          : _deflateLevel;
      await encoder.addFile(entity, '$dirName/$relPath', level);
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
        await inputStream.close();
        log('ZIP extraction completed in ${stopwatch.elapsedMilliseconds} ms');
      }
    } on Exception catch (e, s) {
      Error.throwWithStackTrace(e.toAppException(), s);
    }
  }
}
