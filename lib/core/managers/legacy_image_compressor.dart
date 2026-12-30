import 'dart:io';

import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:path/path.dart' as p;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:weider/core/managers/image_manager.dart';

typedef LegacyCompressionProgress =
    void Function(int processed, int total, int savedBytes);

class LegacyCompressionResult {
  const LegacyCompressionResult({
    required this.processed,
    required this.total,
    required this.compressedCount,
    required this.orphansRemoved,
    required this.savedBytes,
  });

  final int processed;
  final int total;
  final int compressedCount;
  final int orphansRemoved;
  final int savedBytes;

  double get savedMegabytes => savedBytes / (1024 * 1024);
}

abstract final class LegacyImageCompressor {
  LegacyImageCompressor._();

  static const int sizeThresholdBytes = 200 * 1024;
  static const int maxDimension = 800;
  static const int jpegQuality = 75;
  static const String _autoCompressedPrefKey = 'legacy_images_compressed_v1';
  static const Set<String> _supportedExtensions = <String>{
    '.jpg',
    '.jpeg',
    '.png',
    '.webp',
    '.heic',
  };

  static Future<bool> hasRunAutoCompression() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_autoCompressedPrefKey) ?? false;
  }

  static Future<void> markAutoCompressionDone() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_autoCompressedPrefKey, true);
  }

  static Future<LegacyCompressionResult?> compressIfNeededOnce({
    required Set<String> activeImageNames,
    Directory? directory,
    LegacyCompressionProgress? onProgress,
  }) async {
    if (await hasRunAutoCompression()) return null;
    final result = await compressAll(
      activeImageNames: activeImageNames,
      directory: directory,
      onProgress: onProgress,
    );
    await markAutoCompressionDone();
    return result;
  }

  static Future<LegacyCompressionResult> compressAll({
    required Set<String> activeImageNames,
    Directory? directory,
    LegacyCompressionProgress? onProgress,
  }) async {
    final targetDir = directory ?? ImageManager.imagesDirectory;
    final orphansRemoved = await ImageManager.cleanupOrphanedImages(
      activeImageNames,
      directory: targetDir,
    );

    if (!await targetDir.exists()) {
      await markAutoCompressionDone();
      return LegacyCompressionResult(
        processed: 0,
        total: 0,
        compressedCount: 0,
        orphansRemoved: orphansRemoved,
        savedBytes: 0,
      );
    }

    final files = <File>[];
    await for (final entity in targetDir.list(followLinks: false)) {
      if (entity is File && !entity.path.endsWith('.tmp.jpg')) {
        files.add(entity);
      }
    }

    final total = files.length;
    var processed = 0;
    var compressedCount = 0;
    var savedBytes = 0;

    for (final file in files) {
      try {
        final saved = await _compressSingleFile(file);
        if (saved > 0) {
          compressedCount++;
          savedBytes += saved;
        }
      } catch (_) {
        // Keep the original file untouched if compression fails for one file.
      } finally {
        processed++;
        onProgress?.call(processed, total, savedBytes);
      }
    }

    await markAutoCompressionDone();
    return LegacyCompressionResult(
      processed: processed,
      total: total,
      compressedCount: compressedCount,
      orphansRemoved: orphansRemoved,
      savedBytes: savedBytes,
    );
  }

  static Future<int> _compressSingleFile(File file) async {
    final ext = p.extension(file.path).toLowerCase();
    if (!_supportedExtensions.contains(ext)) return 0;

    final originalSize = await file.length();
    if (originalSize <= sizeThresholdBytes) return 0;

    final tempFile = File('${file.path}.tmp.jpg');
    try {
      final compressed = await FlutterImageCompress.compressAndGetFile(
        file.absolute.path,
        tempFile.absolute.path,
        minWidth: maxDimension,
        minHeight: maxDimension,
        quality: jpegQuality,
        format: CompressFormat.jpeg,
      ).timeout(const Duration(seconds: 15));
      if (compressed == null) return 0;

      final outputFile = File(compressed.path);
      if (!await outputFile.exists()) return 0;

      final newSize = await outputFile.length();
      if (newSize <= 0 || newSize >= originalSize) return 0;

      await _replaceAtomically(outputFile, file);
      return originalSize - newSize;
    } finally {
      if (await tempFile.exists()) {
        try {
          await tempFile.delete();
        } catch (_) {}
      }
    }
  }

  static Future<void> _replaceAtomically(File source, File destination) async {
    try {
      await source.rename(destination.path);
    } on FileSystemException {
      await source.copy(destination.path);
      await source.delete();
    }
  }
}
