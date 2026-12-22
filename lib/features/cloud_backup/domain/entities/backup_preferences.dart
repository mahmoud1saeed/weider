import 'package:equatable/equatable.dart';

class BackupPreferences extends Equatable {
  const BackupPreferences({
    this.autoBackupEnabled = false,
    this.includeImages = true,
    this.lastBackupAt,
    this.lastBackedUpMemberCount,
  });

  final bool autoBackupEnabled;
  final bool includeImages;
  final DateTime? lastBackupAt;
  final int? lastBackedUpMemberCount;

  /// True when [currentCount] is 0 or dropped by >= 50% vs the last backup.
  bool isSuspiciousDrop(int currentCount) {
    if (currentCount == 0) return true;
    final previous = lastBackedUpMemberCount;
    if (previous == null || previous <= 0) return false;
    return currentCount * 2 <= previous;
  }

  @override
  List<Object?> get props => [
    autoBackupEnabled,
    includeImages,
    lastBackupAt,
    lastBackedUpMemberCount,
  ];
}
