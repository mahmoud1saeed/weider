import 'dart:typed_data';

class BackupArchive {
  const BackupArchive({
    required this.fileName,
    required this.bytes,
    required this.memberCount,
    required this.schemaVersion,
    required this.exportedAtUtc,
  });

  final String fileName;
  final Uint8List bytes;
  final int memberCount;
  final int schemaVersion;
  final DateTime exportedAtUtc;
}
