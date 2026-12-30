import 'dart:io';

class ZipData {
  final String zipPath;
  final Directory sourceDirectory;
  final Directory imagesDirectory;
  final Set<String>? allowedImageNames;

  const ZipData({
    required this.zipPath,
    required this.sourceDirectory,
    required this.imagesDirectory,
    this.allowedImageNames,
  });
}
