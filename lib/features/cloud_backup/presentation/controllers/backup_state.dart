import 'package:equatable/equatable.dart';
import 'package:weider/features/cloud_backup/domain/entities/backup_preferences.dart';
import 'package:weider/features/cloud_backup/domain/entities/backup_snapshot.dart';

class BackupViewData extends Equatable {
  const BackupViewData({
    this.accountEmail,
    this.preferences = const BackupPreferences(),
    this.currentMemberCount = 0,
    this.snapshots = const <BackupSnapshot>[],
    this.cachedLastBackupTime,
    this.cachedLastBackupSizeBytes,
  });

  final String? accountEmail;
  final BackupPreferences preferences;
  final int currentMemberCount;
  final List<BackupSnapshot> snapshots;
  final DateTime? cachedLastBackupTime;
  final int? cachedLastBackupSizeBytes;

  bool get isSignedIn => accountEmail != null && accountEmail!.isNotEmpty;

  DateTime? get effectiveLastBackupAt =>
      cachedLastBackupTime?.toLocal() ?? preferences.lastBackupAt?.toLocal();

  BackupViewData copyWith({
    String? accountEmail,
    bool clearEmail = false,
    BackupPreferences? preferences,
    int? currentMemberCount,
    List<BackupSnapshot>? snapshots,
    DateTime? cachedLastBackupTime,
    int? cachedLastBackupSizeBytes,
    bool clearCachedMetadata = false,
  }) {
    return BackupViewData(
      accountEmail: clearEmail ? null : (accountEmail ?? this.accountEmail),
      preferences: preferences ?? this.preferences,
      currentMemberCount: currentMemberCount ?? this.currentMemberCount,
      snapshots: snapshots ?? this.snapshots,
      cachedLastBackupTime: clearCachedMetadata
          ? null
          : (cachedLastBackupTime ?? this.cachedLastBackupTime),
      cachedLastBackupSizeBytes: clearCachedMetadata
          ? null
          : (cachedLastBackupSizeBytes ?? this.cachedLastBackupSizeBytes),
    );
  }

  @override
  List<Object?> get props => [
    accountEmail,
    preferences,
    currentMemberCount,
    snapshots,
    cachedLastBackupTime,
    cachedLastBackupSizeBytes,
  ];
}

sealed class BackupState extends Equatable {
  const BackupState(this.data, {this.isRefreshing = false});

  final BackupViewData data;
  final bool isRefreshing;

  bool get isBusy =>
      this is BackupLoading ||
      this is BackupBackingUp ||
      this is BackupRestoring;

  @override
  List<Object?> get props => [data, isRefreshing];
}

final class BackupIdle extends BackupState {
  const BackupIdle(super.data, {super.isRefreshing});
}

final class BackupLoading extends BackupState {
  const BackupLoading(super.data);
}

final class BackupBackingUp extends BackupState {
  const BackupBackingUp(super.data, {this.statusMessage, this.progress});

  final String? statusMessage;
  final double? progress;

  @override
  List<Object?> get props => [data, statusMessage, progress];
}

final class BackupRestoring extends BackupState {
  const BackupRestoring(
    super.data, {
    required this.snapshotId,
    this.statusMessage,
    this.progress,
  });

  final String snapshotId;
  final String? statusMessage;
  final double? progress;

  @override
  List<Object?> get props => [data, snapshotId, statusMessage, progress];
}

final class BackupSuccess extends BackupState {
  const BackupSuccess(
    super.data, {
    required this.message,
    this.didRestore = false,
  });

  final String message;
  final bool didRestore;

  @override
  List<Object?> get props => [data, message, didRestore];
}

final class BackupError extends BackupState {
  const BackupError(super.data, {required this.message});

  final String message;

  @override
  List<Object?> get props => [data, message];
}
