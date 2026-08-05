import 'dart:io';

import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';

abstract final class ImageManager {
  ImageManager._();

  /// `images`
  static const imagesFolder = 'images';

  static late final Directory _imagesDirectory;

  static Future<void> init() async {
    final documents = await getApplicationDocumentsDirectory();

    _imagesDirectory = Directory(p.join(documents.path, imagesFolder));

    if (!await _imagesDirectory.exists()) {
      await _imagesDirectory.create(recursive: true);
    }
  }

  /// `document/images/`
  static Directory get imagesDirectory => _imagesDirectory;

  /// create unique image name with extension passed
  static String createImageName(String extension) {
    return '${const Uuid().v4()}$extension';
  }

  /// get image name from path
  static String getImageName(String imagePath) {
    return p.basename(imagePath);
  }

  /// add `image name` to new `images` directory
  static String getImagePath(String imageName) {
    return p.join((imagesDirectory).path, imageName);
  }

  static File getImageFile(String imageName) {
    return File(getImagePath(imageName));
  }

  /// local path
  static String get getImagesPath => imagesDirectory.path;

  ///1. Get path from image file
  ///2. Save image with new name to path
  static Future<File> save({
    required XFile image,
    required String imageName,
  }) async {
    final path = getImagePath(imageName);

    await image.saveTo(path);

    return File(path);
  }

  static Future<void> move({required String from, required String to}) async {
    final file = File(from);

    try {
      await file.rename(to);
    } on FileSystemException {
      await file.copy(to);
      await file.delete();
    }
  }

  static Future<void> copy({required String from, required String to}) async {
    await File(from).copy(to);
  }

  static Future<void> delete(String imageName) async {
    final file = getImageFile(imageName);

    if (await file.exists()) {
      await file.delete();
    }
  }

  static Future<void> clear() async {
    final directory = imagesDirectory;

    if (!await directory.exists()) return;

    for (final entity in directory.listSync()) {
      if (entity is File) {
        await entity.delete();
      }
    }
  }

  /// check file with image name is exist
  static Future<bool> exists(String imageName) async =>
      await getImageFile(imageName).exists();

  /// check file in this path is exist
  static Future<bool> existsPath(String path) async => await File(path).exists();

  // from `temp/import/images/`
  // to   `document/images/`
  // static Future<void> importImages(Directory sourceDirectory) async {
  //   final destinationDirectory = imagesDirectory;

  //   await for (final entity in sourceDirectory.list()) {
  //     if (entity is! File) continue;

  //     final imageName = p.basename(entity.path);
  //     final destinationPath = p.join(destinationDirectory.path, imageName);

  //     final destinationFile = File(destinationPath);

  //     if (await destinationFile.exists()) {
  //       continue;
  //     }

  //     await move(from: entity.path, to: destinationPath);
  //   }
  // }

  ///- from `temp/import/images/`
  ///- to `document/images/`
  static Future<void> importImage({
    required String imageName,
    required Directory sourceDirectory,
  }) async {
    final sourceFile = File(p.join(sourceDirectory.path, imageName));

    if (!await sourceFile.exists()) {
      return;
    }

    final destinationFile = File(getImagePath(imageName));

    if (await destinationFile.exists()) {
      return;
    }

    await move(from: sourceFile.path, to: destinationFile.path);
  }

  ///- destination = `/temp/export/`
  ///- return `/temp/export/images/`
  static Future<Directory> exportImages({
    required Iterable<String> imageNames,
    required Directory destination,
  }) async {
    final imagesExportDirectory = Directory(
      p.join(destination.path, ImageManager.imagesFolder),
    );

    await imagesExportDirectory.create(recursive: true);

    for (final imageName in imageNames) {
      final sourceFile = getImageFile(imageName);

      if (!await sourceFile.exists()) {
        continue;
      }

      final destinationFile = File(
        p.join(imagesExportDirectory.path, imageName),
      );

      await copy(from: sourceFile.path, to: destinationFile.path);
    }

    return imagesExportDirectory;
  }

  /*
  ImageManager
│
├── Local Images
├── Save
├── Delete
├── Move
└── Paths
  
  CloudinaryImageRepository
│
├── upload()
├── download()
├── delete()
└── getUrl()

   */
}
