import 'package:equatable/equatable.dart';

class CachedBackupSession extends Equatable {
  const CachedBackupSession({
    this.accountEmail,
    this.lastBackupTime,
    this.lastBackupSizeBytes,
  });

  final String? accountEmail;
  final DateTime? lastBackupTime;
  final int? lastBackupSizeBytes;

  bool get hasAccount => accountEmail != null && accountEmail!.isNotEmpty;

  CachedBackupSession copyWith({
    String? accountEmail,
    DateTime? lastBackupTime,
    int? lastBackupSizeBytes,
  }) {
    return CachedBackupSession(
      accountEmail: accountEmail ?? this.accountEmail,
      lastBackupTime: lastBackupTime ?? this.lastBackupTime,
      lastBackupSizeBytes: lastBackupSizeBytes ?? this.lastBackupSizeBytes,
    );
  }

  @override
  List<Object?> get props => [
    accountEmail,
    lastBackupTime,
    lastBackupSizeBytes,
  ];
}
