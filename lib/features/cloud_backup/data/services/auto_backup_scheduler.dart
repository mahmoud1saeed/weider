import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:weider/core/managers/legacy_image_compressor.dart';
import 'package:weider/features/cloud_backup/data/services/backup_archive_service.dart';
import 'package:weider/features/cloud_backup/data/services/backup_preferences_store.dart';
import 'package:weider/features/cloud_backup/data/services/google_drive_backup_service.dart';
import 'package:weider/features/cloud_backup/domain/entities/backup_archive.dart';

class AutoBackupScheduler {
  AutoBackupScheduler({
    required BackupPreferencesStore preferencesStore,
    required BackupArchiveService archiveService,
    required GoogleDriveBackupService driveService,
    Connectivity? connectivity,
  }) : _preferencesStore = preferencesStore,
       _archiveService = archiveService,
       _driveService = driveService,
       _connectivity = connectivity ?? Connectivity();

  final BackupPreferencesStore _preferencesStore;
  final BackupArchiveService _archiveService;
  final GoogleDriveBackupService _driveService;
  final Connectivity _connectivity;

  bool _isRunning = false;

  Future<void> runIfDue() async {
    if (_isRunning) return;
    _isRunning = true;
    BackupArchive? archive;
    try {
      final prefs = await _preferencesStore.read();
      if (!prefs.autoBackupEnabled) return;
      if (!_preferencesStore.isAutoBackupDue(prefs)) return;

      // Accidental-deletion guard: never overwrite good backups with wiped data.
      final activeCount = _archiveService.countActiveMembers();
      if (prefs.isSuspiciousDrop(activeCount)) return;

      final connectivity = await _connectivity.checkConnectivity();
      final isOnline = connectivity.any((r) => r != ConnectivityResult.none);
      if (!isOnline) return;

      final account = await _driveService.tryRestoreSession();
      if (account == null) return;
      if (!await _driveService.hasSilentAuthorization()) return;

      if (prefs.includeImages) {
        await LegacyImageCompressor.compressIfNeededOnce(
          activeImageNames: _archiveService.collectActiveImageNames(),
        );
      }

      archive = await _archiveService.export(
        includeImages: prefs.includeImages,
      );
      await _driveService.uploadBackup(
        archive.zipFile,
        archive.memberCount,
        interactive: false,
      );
      await _preferencesStore.recordSuccessfulBackup(
        timestampUtc: archive.exportedAtUtc,
        memberCount: archive.memberCount,
      );
    } catch (_) {
      // Auto-backup runs silently in the background; failures are non-fatal.
    } finally {
      await _archiveService.deleteTempFile(archive?.zipFile);
      _isRunning = false;
    }
  }
}
