import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:weider/core/managers/image_manager.dart';

typedef ImageExistsFn = Future<bool> Function(String imageName);
typedef GetImageFileFn = Future<File> Function(String imageName);
typedef SaveReceivedImageFn =
    Future<void> Function(String sourceFilePath, String imageName);

/// Handles safe image persistence, manifest temp files, and session cleanup.
class SyncFileTransferHandler {
  final ImageExistsFn imageExists;
  final GetImageFileFn getImageFile;
  final SaveReceivedImageFn saveReceivedImage;

  SyncFileTransferHandler({
    ImageExistsFn? imageExists,
    GetImageFileFn? getImageFile,
    SaveReceivedImageFn? saveReceivedImage,
  }) : imageExists = imageExists ?? ImageManager.exists,
       getImageFile =
           getImageFile ?? ((name) async => ImageManager.getImageFile(name)),
       saveReceivedImage = saveReceivedImage ?? defaultSaveReceivedImage;

  static Future<void> defaultSaveReceivedImage(
    String sourceFilePath,
    String imageName,
  ) async {
    final safeName = p.basename(imageName);
    if (safeName != imageName || safeName.isEmpty) {
      throw ArgumentError.value(imageName, 'imageName', 'Invalid image name');
    }
    final destPath = ImageManager.getImagePath(safeName);
    final sourceFile = File(sourceFilePath);
    if (!await sourceFile.exists()) return;
    await sourceFile.copy(destPath);
    try {
      await sourceFile.delete();
    } catch (_) {
      // Ignore cleanup errors for cache files.
    }
  }

  String? validateSafeName(String rawName) {
    final safeName = p.basename(rawName);
    if (safeName != rawName || safeName.isEmpty) return null;
    return safeName;
  }

  Future<File> writeManifestTempFile(Directory tempDir, String json) async {
    final manifestFile = File(p.join(tempDir.path, 'manifest.json'));
    await manifestFile.writeAsString(json, flush: true);
    return manifestFile;
  }

  Future<String> readTextFile(String filePath) => File(filePath).readAsString();

  Future<File?> resolveExistingImage(String rawName) async {
    final safeName = validateSafeName(rawName);
    if (safeName == null) return null;
    if (!(await imageExists(safeName))) return null;
    final imageFile = await getImageFile(safeName);
    if (!await imageFile.exists()) return null;
    return imageFile;
  }

  Future<void> cleanupSessionFiles({
    required Iterable<String> trackedFiles,
    required Directory tempDir,
  }) async {
    for (final path in trackedFiles) {
      await tryDeleteFile(path);
    }
    try {
      if (await tempDir.exists()) {
        await tempDir.delete(recursive: true);
      }
    } catch (_) {
      // Ignore cleanup errors.
    }
  }

  Future<void> tryDeleteFile(String path) async {
    try {
      final file = File(path);
      if (await file.exists()) {
        await file.delete();
      }
    } catch (_) {
      // Ignore cleanup errors.
    }
  }
}
