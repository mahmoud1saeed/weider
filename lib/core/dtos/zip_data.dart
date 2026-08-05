import 'dart:io';

class ZipData {
  final String zipPath;
  final Directory sourceDirectory;

  const ZipData({
    required this.zipPath,
    required this.sourceDirectory,
  });
}
