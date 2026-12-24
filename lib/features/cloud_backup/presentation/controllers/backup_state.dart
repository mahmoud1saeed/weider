import 'package:equatable/equatable.dart';
import 'package:weider/features/cloud_backup/domain/entities/backup_preferences.dart';
import 'package:weider/features/cloud_backup/domain/entities/backup_snapshot.dart';

class BackupViewData extends Equatable {
  const BackupViewData({
    this.accountEmail,
    this.preferences = const BackupPreferences(),
    this.currentMemberCount = 0,
    this.snapshots = const <BackupSnapshot>[],
  });

  final String? accountEmail;
  final BackupPreferences preferences;
  final int currentMemberCount;
  final List<BackupSnapshot> snapshots;

  bool get isSignedIn => accountEmail != null && accountEmail!.isNotEmpty;

  BackupViewData copyWith({
    String? accountEmail,
    bool clearEmail = false,
    BackupPreferences? preferences,
    int? currentMemberCount,
    List<BackupSnapshot>? snapshots,
  }) {
    return BackupViewData(
      accountEmail: clearEmail ? null : (accountEmail ?? this.accountEmail),
      preferences: preferences ?? this.preferences,
      currentMemberCount: currentMemberCount ?? this.currentMemberCount,
      snapshots: snapshots ?? this.snapshots,
    );
  }

  @override
  List<Object?> get props => [
    accountEmail,
    preferences,
    currentMemberCount,
    snapshots,
  ];
}

sealed class BackupState extends Equatable {
  const BackupState(this.data);

  final BackupViewData data;

  bool get isBusy =>
      this is BackupLoading ||
      this is BackupBackingUp ||
      this is BackupRestoring;

  @override
  List<Object?> get props => [data];
}

final class BackupIdle extends BackupState {
  const BackupIdle(super.data);
}

final class BackupLoading extends BackupState {
  const BackupLoading(super.data);
}

final class BackupBackingUp extends BackupState {
  const BackupBackingUp(super.data);
}

final class BackupRestoring extends BackupState {
  const BackupRestoring(super.data, {required this.snapshotId});

  final String snapshotId;

  @override
  List<Object?> get props => [data, snapshotId];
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
