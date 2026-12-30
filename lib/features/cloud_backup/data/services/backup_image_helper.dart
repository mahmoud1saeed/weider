import 'dart:io';

import 'package:archive/archive.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:weider/core/managers/image_manager.dart';
import 'package:weider/features/user/data/models/user_model/user_model.dart';

class BackupImageHelper {
  BackupImageHelper._();

  static const String imagesPrefix = 'images/';

  static Set<String> collectReferencedImageNames(Iterable<UserModel> users) {
    final names = <String>{};
    for (final user in users) {
      final name = user.imageName?.trim();
      if (name != null && name.isNotEmpty) {
        names.add(p.basename(name));
        continue;
      }
      final rawPath = user.imagePath?.trim();
      if (rawPath != null && rawPath.isNotEmpty && !_isRemoteUrl(rawPath)) {
        names.add(p.basename(rawPath));
      }
    }
    return names;
  }

  static Future<void> packImages(
    Archive archive,
    Iterable<UserModel> users,
  ) async {
    final addedNames = <String>{};
    for (final user in users) {
      final candidate = await _findUserImageFile(user);
      if (candidate == null) continue;
      final baseName = p.basename(candidate.path);
      if (baseName.isEmpty || !addedNames.add(baseName)) continue;
      final bytes = await candidate.readAsBytes();
      archive.addFile(
        ArchiveFile('$imagesPrefix$baseName', bytes.length, bytes),
      );
    }
  }

  static Future<Directory> resolveImagesDirectory() async {
    final docsDir = await getApplicationDocumentsDirectory();
    final imagesDir = Directory(
      p.join(docsDir.path, ImageManager.imagesFolder),
    );
    if (!await imagesDir.exists()) {
      await imagesDir.create(recursive: true);
    }
    return imagesDir;
  }

  static Future<Map<String, String>> extractImages(
    Archive archive,
    Directory imagesDir,
  ) async {
    final extracted = <String, String>{};
    for (final entry in archive) {
      if (!entry.isFile || !entry.name.startsWith(imagesPrefix)) continue;
      final baseName = p.basename(entry.name);
      if (baseName.isEmpty || baseName == '.' || baseName == '..') continue;
      final targetPath = p.join(imagesDir.path, baseName);
      final outFile = File(targetPath);
      await outFile.writeAsBytes(entry.content as List<int>, flush: true);
      extracted[baseName] = targetPath;
    }
    return extracted;
  }

  static Map<String, UserModel> rebindImagePaths(
    Map<String, UserModel> users,
    Directory imagesDir,
    Map<String, String> extractedPaths,
  ) {
    final result = <String, UserModel>{};
    for (final entry in users.entries) {
      final user = entry.value;
      final imageName = user.imageName?.trim();
      final rawPath = user.imagePath?.trim();
      final isRemote = _isRemoteUrl(rawPath);
      final pathBase = (!isRemote && rawPath != null && rawPath.isNotEmpty)
          ? p.basename(rawPath)
          : null;
      final resolvedName = (imageName != null && imageName.isNotEmpty)
          ? p.basename(imageName)
          : pathBase;

      if (resolvedName != null && extractedPaths.containsKey(resolvedName)) {
        result[entry.key] = user.copyWith(
          imageName: resolvedName,
          imagePath: extractedPaths[resolvedName],
        );
      } else if (resolvedName != null &&
          File(p.join(imagesDir.path, resolvedName)).existsSync()) {
        result[entry.key] = user.copyWith(
          imageName: resolvedName,
          imagePath: p.join(imagesDir.path, resolvedName),
        );
      } else {
        result[entry.key] = user;
      }
    }
    return result;
  }

  static Future<File?> _findUserImageFile(UserModel user) async {
    final name = user.imageName?.trim();
    if (name != null && name.isNotEmpty) {
      try {
        final file = ImageManager.getImageFile(name);
        if (await file.exists()) return file;
      } catch (_) {
        // Fallback to imagePath if ImageManager is not initialized.
      }
    }
    final rawPath = user.imagePath?.trim();
    if (rawPath == null || rawPath.isEmpty || _isRemoteUrl(rawPath)) {
      return null;
    }
    final file = File(rawPath);
    return await file.exists() ? file : null;
  }

  static bool _isRemoteUrl(String? path) =>
      path != null &&
      (path.startsWith('http://') || path.startsWith('https://'));
}
