import 'package:weider/features/cloud_backup/data/services/backup_archive_service.dart';
import 'package:weider/features/cloud_backup/data/services/backup_preferences_store.dart';
import 'package:weider/features/cloud_backup/data/services/google_drive_auth_helper.dart';
import 'package:weider/features/cloud_backup/data/services/google_drive_backup_service.dart';
import 'package:weider/features/cloud_backup/domain/entities/backup_exception.dart';
import 'package:weider/features/cloud_backup/domain/entities/backup_snapshot.dart';
import 'package:weider/features/cloud_backup/presentation/controllers/backup_restore_runner.dart';
import 'package:weider/features/cloud_backup/presentation/controllers/backup_state.dart';

class BackupSessionCoordinator {
  const BackupSessionCoordinator({
    required BackupPreferencesStore preferencesStore,
    required BackupArchiveService archiveService,
    required GoogleDriveBackupService driveService,
  }) : _preferencesStore = preferencesStore,
       _archiveService = archiveService,
       _driveService = driveService;

  final BackupPreferencesStore _preferencesStore;
  final BackupArchiveService _archiveService;
  final GoogleDriveBackupService _driveService;

  BackupViewData initialData() {
    final cached = _preferencesStore.readCachedSessionSync();
    return BackupViewData(
      accountEmail: cached?.accountEmail,
      cachedLastBackupTime: cached?.lastBackupTime,
      cachedLastBackupSizeBytes: cached?.lastBackupSizeBytes,
    );
  }

  Future<BackupViewData> hydrateFromCache(BackupViewData current) async {
    final prefs = await _preferencesStore.read();
    final cached = await _preferencesStore.readCachedSession();
    return current.copyWith(
      preferences: prefs,
      currentMemberCount: _archiveService.countActiveMembers(),
      accountEmail: cached.accountEmail,
      cachedLastBackupTime: cached.lastBackupTime,
      cachedLastBackupSizeBytes: cached.lastBackupSizeBytes,
    );
  }

  Future<BackupViewData> refreshSilently(BackupViewData hydrated) async {
    final result = await _driveService.tryRestoreSessionResult();
    switch (result.status) {
      case SessionRestoreStatus.unavailable:
        return hydrated;
      case SessionRestoreStatus.unauthenticated:
        await _preferencesStore.clearCachedSession();
        return hydrated.copyWith(
          clearEmail: true,
          clearCachedMetadata: true,
          snapshots: const <BackupSnapshot>[],
        );
      case SessionRestoreStatus.restored:
        final account = result.account!;
        await _preferencesStore.saveCachedAccountEmail(account.email);
        var next = hydrated.copyWith(accountEmail: account.email);
        try {
          if (await _driveService.hasSilentAuthorization()) {
            final snapshots = await _driveService.listSnapshots(
              interactive: false,
            );
            next = await withCachedSnapshots(next, snapshots);
          }
        } catch (_) {
          // Offline or Drive failure: keep cached account and last backup info.
        }
        return next;
    }
  }

  Future<BackupViewData> signIn(BackupViewData current) async {
    final account = await _driveService.signIn();
    await _preferencesStore.saveCachedAccountEmail(account.email);
    final snapshots = await _driveService.listSnapshots(interactive: true);
    return withCachedSnapshots(
      current.copyWith(
        accountEmail: account.email,
        currentMemberCount: _archiveService.countActiveMembers(),
      ),
      snapshots,
    );
  }

  Future<BackupViewData> signOut(BackupViewData current) async {
    await _driveService.signOut();
    await _preferencesStore.clearCachedSession();
    return current.copyWith(
      clearEmail: true,
      clearCachedMetadata: true,
      snapshots: const <BackupSnapshot>[],
    );
  }

  Future<BackupViewData> refreshSnapshots(BackupViewData current) async {
    final snapshots = await _driveService.listSnapshots(interactive: true);
    return withCachedSnapshots(current, snapshots);
  }

  Future<BackupViewData> ensureAuthenticated(BackupViewData current) async {
    if (_driveService.isSignedIn) return current;
    final result = await _driveService.tryRestoreSessionResult();
    switch (result.status) {
      case SessionRestoreStatus.restored:
        final account = result.account!;
        await _preferencesStore.saveCachedAccountEmail(account.email);
        return current.copyWith(accountEmail: account.email);
      case SessionRestoreStatus.unauthenticated:
        await _preferencesStore.clearCachedSession();
        throw const BackupException(
          'انتهت جلسة Google. يرجى تسجيل الدخول مرة أخرى.',
        );
      case SessionRestoreStatus.unavailable:
        throw const BackupException(
          'تعذّر التحقق من حساب Google. تأكد من الاتصال بالإنترنت وحاول مرة أخرى.',
        );
    }
  }

  Future<BackupViewData> recordUploadedBackup(
    BackupViewData current, {
    required BackupSnapshot saved,
    required int memberCount,
  }) async {
    final savedAtUtc = saved.createdAt.toUtc();
    await _preferencesStore.recordSuccessfulBackup(
      timestampUtc: savedAtUtc,
      memberCount: memberCount,
      sizeBytes: saved.sizeBytes,
    );
    final prefs = await _preferencesStore.read();
    List<BackupSnapshot> snapshots = <BackupSnapshot>[saved];
    try {
      final fetched = await _driveService.listSnapshots(interactive: false);
      if (fetched.isNotEmpty) snapshots = fetched;
    } catch (_) {
      // Upload already succeeded; keep the saved snapshot if listing blips.
    }
    return withCachedSnapshots(
      current.copyWith(
        preferences: prefs,
        currentMemberCount: memberCount,
        cachedLastBackupTime: savedAtUtc,
        cachedLastBackupSizeBytes: saved.sizeBytes,
      ),
      snapshots,
    );
  }

  BackupViewData resolveErrorData(BackupViewData data) {
    final hasCached =
        _preferencesStore.readCachedSessionSync()?.hasAccount ?? true;
    if (_driveService.isSignedIn || hasCached) return data;
    return data.copyWith(
      clearEmail: true,
      clearCachedMetadata: true,
      snapshots: const <BackupSnapshot>[],
    );
  }

  Future<BackupViewData> restoreSnapshot(
    BackupViewData current,
    BackupSnapshot snapshot, {
    BackupRestoreStageCallback? onStage,
  }) {
    return BackupRestoreRunner(
      archiveService: _archiveService,
      driveService: _driveService,
    ).run(current, snapshot, onStage: onStage);
  }

  Future<BackupViewData> withCachedSnapshots(
    BackupViewData data,
    List<BackupSnapshot> snapshots,
  ) async {
    if (snapshots.isEmpty) return data.copyWith(snapshots: snapshots);
    final latest = snapshots.first;
    final utc = latest.createdAt.toUtc();
    await _preferencesStore.saveLastBackupMetadata(
      timestampUtc: utc,
      sizeBytes: latest.sizeBytes,
    );
    return data.copyWith(
      snapshots: snapshots,
      cachedLastBackupTime: utc,
      cachedLastBackupSizeBytes: latest.sizeBytes,
    );
  }
}
