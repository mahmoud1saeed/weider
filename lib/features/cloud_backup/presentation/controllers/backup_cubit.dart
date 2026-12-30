import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:weider/features/cloud_backup/data/services/backup_archive_service.dart';
import 'package:weider/features/cloud_backup/data/services/backup_preferences_store.dart';
import 'package:weider/features/cloud_backup/data/services/google_drive_backup_service.dart';
import 'package:weider/features/cloud_backup/domain/entities/backup_exception.dart';
import 'package:weider/features/cloud_backup/domain/entities/backup_preferences.dart';
import 'package:weider/features/cloud_backup/domain/entities/backup_snapshot.dart';
import 'package:weider/features/cloud_backup/presentation/controllers/backup_progress_formatter.dart';
import 'package:weider/features/cloud_backup/presentation/controllers/backup_runner.dart';
import 'package:weider/features/cloud_backup/presentation/controllers/backup_session_coordinator.dart';
import 'package:weider/features/cloud_backup/presentation/controllers/backup_state.dart';

class BackupCubit extends Cubit<BackupState> {
  BackupCubit({
    required BackupPreferencesStore preferencesStore,
    required BackupArchiveService archiveService,
    required GoogleDriveBackupService driveService,
  }) : this._(
         preferencesStore,
         archiveService,
         driveService,
         BackupSessionCoordinator(
           preferencesStore: preferencesStore,
           archiveService: archiveService,
           driveService: driveService,
         ),
       );

  BackupCubit._(
    this._preferencesStore,
    this._archiveService,
    GoogleDriveBackupService driveService,
    this._coordinator,
  ) : _runner = BackupRunner(
        archiveService: _archiveService,
        driveService: driveService,
        coordinator: _coordinator,
      ),
      super(BackupIdle(_coordinator.initialData()));

  final BackupPreferencesStore _preferencesStore;
  final BackupArchiveService _archiveService;
  final BackupSessionCoordinator _coordinator;
  final BackupRunner _runner;
  int _sessionEpoch = 0;
  Future<BackupViewData>? _inFlightRefresh;

  bool shouldWarnBeforeBackup() =>
      state.data.preferences.isSuspiciousDrop(state.data.currentMemberCount);

  Set<String> collectActiveImageNames() =>
      _archiveService.collectActiveImageNames();

  void _safeEmit(BackupState next) {
    if (!isClosed) emit(next);
  }

  Future<void> load() async {
    final epoch = ++_sessionEpoch;
    final hydrated = await _coordinator.hydrateFromCache(state.data);
    if (epoch != _sessionEpoch || isClosed) return;
    _safeEmit(BackupIdle(hydrated, isRefreshing: true));
    final refresh = _coordinator.refreshSilently(hydrated);
    _inFlightRefresh = refresh;
    try {
      final refreshed = await refresh;
      if (epoch == _sessionEpoch) {
        _safeEmit(BackupIdle(refreshed, isRefreshing: false));
      }
    } on Object catch (e, s) {
      debugPrint('BackupCubit.load failed: $e\n$s');
      if (epoch == _sessionEpoch) {
        _safeEmit(BackupIdle(hydrated, isRefreshing: false));
      }
    } finally {
      if (identical(_inFlightRefresh, refresh)) _inFlightRefresh = null;
    }
  }

  Future<void> signIn() async {
    if (state.isBusy) return;
    ++_sessionEpoch;
    _safeEmit(BackupLoading(state.data));
    try {
      final next = await _coordinator.signIn(state.data);
      _safeEmit(BackupSuccess(next, message: 'تم ربط حساب Google Drive بنجاح.'));
    } on BackupException catch (e) {
      _safeEmit(BackupError(state.data, message: e.message));
    } on Object catch (e, s) {
      debugPrint('BackupCubit.signIn failed: $e\n$s');
      _safeEmit(BackupError(state.data, message: 'تعذّر تسجيل الدخول بحساب Google. حاول مرة أخرى.'));
    }
  }

  Future<void> signOut() async {
    if (state.isBusy) return;
    ++_sessionEpoch;
    _safeEmit(BackupLoading(state.data));
    try {
      final next = await _coordinator.signOut(state.data);
      _safeEmit(BackupSuccess(next, message: 'تم تسجيل الخروج من حساب Google.'));
    } catch (_) {
      _safeEmit(BackupError(state.data, message: 'تعذّر تسجيل الخروج الآن.'));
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
    final p = state.data.preferences;
    final prefs = BackupPreferences(
      autoBackupEnabled: autoBackupEnabled ?? p.autoBackupEnabled,
      includeImages: includeImages ?? p.includeImages,
      lastBackupAt: p.lastBackupAt,
      lastBackedUpMemberCount: p.lastBackedUpMemberCount,
    );
    _safeEmit(BackupIdle(state.data.copyWith(preferences: prefs), isRefreshing: state.isRefreshing));
  }

  Future<void> refreshSnapshots() async {
    if (state.isBusy || !state.data.isSignedIn) return;
    ++_sessionEpoch;
    _safeEmit(BackupLoading(state.data));
    try {
      _safeEmit(BackupIdle(await _coordinator.refreshSnapshots(state.data)));
    } on BackupException catch (e) {
      _safeEmit(BackupError(state.data, message: e.message));
    } catch (_) {
      _safeEmit(BackupError(state.data, message: 'تعذّر تحديث قائمة النسخ.'));
    }
  }

  Future<void> backupNow() async {
    if (state.isBusy) return;
    ++_sessionEpoch;
    final initial = state.data;
    _emitBackingUp(initial, BackupProgressFormatter.preparingArchive);
    try {
      final next = await _runner.run(
        initial,
        pendingRefresh: _inFlightRefresh,
        onStage: _emitBackingUp,
      );
      _safeEmit(BackupSuccess(next, message: 'تم رفع النسخة الاحتياطية إلى Google Drive بنجاح.'));
    } on BackupException catch (e, s) {
      debugPrint('BackupCubit.backupNow failed: ${e.message} | ${e.cause}\n$s');
      _emitBackupError(initial, e.message);
    } on Object catch (e, s) {
      debugPrint('BackupCubit.backupNow unexpected error: $e\n$s');
      _emitBackupError(initial, 'فشل إنشاء أو رفع النسخة الاحتياطية.');
    } finally {
      if (state is BackupBackingUp) _safeEmit(BackupIdle(state.data));
    }
  }

  void _emitBackingUp(BackupViewData data, String status, {double? progress}) =>
      _safeEmit(BackupBackingUp(data, statusMessage: status, progress: progress));

  void _emitRestoring(BackupViewData data, String id, String status, {double? progress}) =>
      _safeEmit(BackupRestoring(data, snapshotId: id, statusMessage: status, progress: progress));

  void _emitBackupError(BackupViewData data, String message) =>
      _safeEmit(BackupError(_coordinator.resolveErrorData(data), message: message));

  Future<void> restoreSnapshot(BackupSnapshot snapshot) async {
    if (state.isBusy) return;
    final initial = state.data;
    final initialLabel = BackupProgressFormatter.formatDownload(0, snapshot.sizeBytes);
    final initialRatio = BackupProgressFormatter.computeRatio(0, snapshot.sizeBytes);
    _emitRestoring(initial, snapshot.id, initialLabel, progress: initialRatio);
    try {
      final next = await _coordinator.restoreSnapshot(
        initial,
        snapshot,
        onStage: (status, {progress}) =>
            _emitRestoring(initial, snapshot.id, status, progress: progress),
      );
      final count = next.currentMemberCount;
      _safeEmit(BackupSuccess(next, message: 'تمت استعادة $count عضو بنجاح.', didRestore: true));
    } on BackupException catch (e) {
      _safeEmit(BackupError(initial, message: e.message));
    } on Object catch (e, s) {
      debugPrint('BackupCubit.restoreSnapshot failed: $e\n$s');
      _safeEmit(BackupError(initial, message: 'تعذّرت استعادة النسخة الاحتياطية.'));
    }
  }
}
