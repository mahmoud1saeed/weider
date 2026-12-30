import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:weider/core/managers/legacy_image_compressor.dart';
import 'package:weider/features/cloud_backup/data/services/backup_archive_service.dart';
import 'package:weider/features/cloud_backup/data/services/backup_preferences_store.dart';
import 'package:weider/features/cloud_backup/data/services/google_drive_backup_service.dart';
import 'package:weider/features/cloud_backup/domain/entities/backup_archive.dart';
import 'package:weider/features/cloud_backup/domain/entities/backup_exception.dart';
import 'package:weider/features/cloud_backup/domain/entities/backup_preferences.dart';
import 'package:weider/features/cloud_backup/domain/entities/backup_snapshot.dart';
import 'package:weider/features/cloud_backup/presentation/controllers/backup_state.dart';

class BackupCubit extends Cubit<BackupState> {
  BackupCubit({
    required BackupPreferencesStore preferencesStore,
    required BackupArchiveService archiveService,
    required GoogleDriveBackupService driveService,
  }) : _preferencesStore = preferencesStore,
       _archiveService = archiveService,
       _driveService = driveService,
       super(const BackupIdle(BackupViewData()));

  final BackupPreferencesStore _preferencesStore;
  final BackupArchiveService _archiveService;
  final GoogleDriveBackupService _driveService;

  bool shouldWarnBeforeBackup() =>
      state.data.preferences.isSuspiciousDrop(state.data.currentMemberCount);

  Set<String> collectActiveImageNames() =>
      _archiveService.collectActiveImageNames();

  Future<void> load() async {
    emit(BackupLoading(state.data));
    final prefs = await _preferencesStore.read();
    final activeCount = _archiveService.countActiveMembers();
    final account = await _driveService.tryRestoreSession();

    var data = state.data.copyWith(
      preferences: prefs,
      currentMemberCount: activeCount,
      accountEmail: account?.email,
      clearEmail: account == null,
      snapshots: account == null ? const <BackupSnapshot>[] : null,
    );

    if (account != null && await _driveService.hasSilentAuthorization()) {
      try {
        final snapshots = await _driveService.listSnapshots(interactive: false);
        data = data.copyWith(snapshots: snapshots);
      } catch (_) {}
    }
    emit(BackupIdle(data));
  }

  Future<void> signIn() async {
    if (state.isBusy) return;
    emit(BackupLoading(state.data));
    try {
      final account = await _driveService.signIn();
      final snapshots = await _driveService.listSnapshots(interactive: true);
      emit(
        BackupSuccess(
          state.data.copyWith(
            accountEmail: account.email,
            snapshots: snapshots,
            currentMemberCount: _archiveService.countActiveMembers(),
          ),
          message: 'تم ربط حساب Google Drive بنجاح.',
        ),
      );
    } on BackupException catch (e) {
      emit(BackupError(state.data, message: e.message));
    } catch (_) {
      emit(
        BackupError(
          state.data,
          message: 'تعذّر تسجيل الدخول بحساب Google. حاول مرة أخرى.',
        ),
      );
    }
  }

  Future<void> signOut() async {
    if (state.isBusy) return;
    emit(BackupLoading(state.data));
    try {
      await _driveService.signOut();
      emit(
        BackupSuccess(
          state.data.copyWith(
            clearEmail: true,
            snapshots: const <BackupSnapshot>[],
          ),
          message: 'تم تسجيل الخروج من حساب Google.',
        ),
      );
    } catch (_) {
      emit(BackupError(state.data, message: 'تعذّر تسجيل الخروج الآن.'));
    }
  }

  Future<void> setAutoBackup(bool enabled) async {
    await _preferencesStore.setAutoBackupEnabled(enabled);
    _emitUpdatedPrefs(autoBackupEnabled: enabled);
  }

  Future<void> setIncludeImages(bool enabled) async {
    await _preferencesStore.setIncludeImages(enabled);
    _emitUpdatedPrefs(includeImages: enabled);
  }

  void _emitUpdatedPrefs({bool? autoBackupEnabled, bool? includeImages}) {
    final prefs = state.data.preferences;
    emit(
      BackupIdle(
        state.data.copyWith(
          preferences: BackupPreferences(
            autoBackupEnabled: autoBackupEnabled ?? prefs.autoBackupEnabled,
            includeImages: includeImages ?? prefs.includeImages,
            lastBackupAt: prefs.lastBackupAt,
            lastBackedUpMemberCount: prefs.lastBackedUpMemberCount,
          ),
        ),
      ),
    );
  }

  Future<void> refreshSnapshots() async {
    if (state.isBusy || !state.data.isSignedIn) return;
    emit(BackupLoading(state.data));
    try {
      final snapshots = await _driveService.listSnapshots(interactive: true);
      emit(BackupIdle(state.data.copyWith(snapshots: snapshots)));
    } on BackupException catch (e) {
      emit(BackupError(state.data, message: e.message));
    } catch (_) {
      emit(BackupError(state.data, message: 'تعذّر تحديث قائمة النسخ.'));
    }
  }

  Future<void> backupNow() async {
    if (state.isBusy) return;
    emit(BackupBackingUp(state.data));
    BackupArchive? archive;
    try {
      if (state.data.preferences.includeImages) {
        await LegacyImageCompressor.compressIfNeededOnce(
          activeImageNames: _archiveService.collectActiveImageNames(),
        );
      }
      archive = await _archiveService.export(
        includeImages: state.data.preferences.includeImages,
      );
      await _driveService.uploadBackup(
        archive.zipFile,
        archive.memberCount,
        interactive: true,
      );
      await _preferencesStore.recordSuccessfulBackup(
        timestampUtc: archive.exportedAtUtc,
        memberCount: archive.memberCount,
      );
      final prefs = await _preferencesStore.read();
      final snapshots = await _driveService.listSnapshots(interactive: false);
      emit(
        BackupSuccess(
          state.data.copyWith(
            preferences: prefs,
            currentMemberCount: archive.memberCount,
            snapshots: snapshots,
          ),
          message: 'تم رفع النسخة الاحتياطية إلى Google Drive بنجاح.',
        ),
      );
    } on BackupException catch (e) {
      emit(BackupError(state.data, message: e.message));
    } catch (_) {
      emit(
        BackupError(state.data, message: 'فشل إنشاء أو رفع النسخة الاحتياطية.'),
      );
    } finally {
      await _archiveService.deleteTempFile(archive?.zipFile);
    }
  }

  Future<void> restoreSnapshot(BackupSnapshot snapshot) async {
    if (state.isBusy) return;
    emit(BackupRestoring(state.data, snapshotId: snapshot.id));
    try {
      final bytes = await _driveService.downloadBackup(snapshot.id);
      final restoredCount = await _archiveService.restore(bytes);
      emit(
        BackupSuccess(
          state.data.copyWith(currentMemberCount: restoredCount),
          message: 'تمت استعادة $restoredCount عضو بنجاح.',
          didRestore: true,
        ),
      );
    } on BackupException catch (e) {
      emit(BackupError(state.data, message: e.message));
    } catch (_) {
      emit(
        BackupError(state.data, message: 'تعذّرت استعادة النسخة الاحتياطية.'),
      );
    }
  }
}
