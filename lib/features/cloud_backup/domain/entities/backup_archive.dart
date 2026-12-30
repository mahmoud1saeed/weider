import 'dart:io';

class BackupArchive {
  const BackupArchive({
    required this.fileName,
    required this.zipFile,
    required this.memberCount,
    required this.schemaVersion,
    required this.exportedAtUtc,
  });

  final String fileName;
  final File zipFile;
  final int memberCount;
  final int schemaVersion;
  final DateTime exportedAtUtc;
}
