import 'package:equatable/equatable.dart';

class BackupSnapshot extends Equatable {
  const BackupSnapshot({
    required this.id,
    required this.name,
    required this.createdAt,
    required this.sizeBytes,
    required this.memberCount,
    required this.schemaVersion,
  });

  final String id;
  final String name;
  final DateTime createdAt;
  final int sizeBytes;
  final int memberCount;
  final int schemaVersion;

  @override
  List<Object?> get props => [
    id,
    name,
    createdAt,
    sizeBytes,
    memberCount,
    schemaVersion,
  ];
}
