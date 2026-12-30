import 'package:weider/core/managers/legacy_image_compressor.dart';
import 'package:weider/features/cloud_backup/data/services/backup_archive_service.dart';
import 'package:weider/features/cloud_backup/data/services/google_drive_backup_service.dart';
import 'package:weider/features/cloud_backup/domain/entities/backup_archive.dart';
import 'package:weider/features/cloud_backup/presentation/controllers/backup_progress_formatter.dart';
import 'package:weider/features/cloud_backup/presentation/controllers/backup_session_coordinator.dart';
import 'package:weider/features/cloud_backup/presentation/controllers/backup_state.dart';

typedef BackupStageCallback =
    void Function(BackupViewData data, String status, {double? progress});

class BackupRunner {
  const BackupRunner({
    required BackupArchiveService archiveService,
    required GoogleDriveBackupService driveService,
    required BackupSessionCoordinator coordinator,
  }) : _archiveService = archiveService,
       _driveService = driveService,
       _coordinator = coordinator;

  final BackupArchiveService _archiveService;
  final GoogleDriveBackupService _driveService;
  final BackupSessionCoordinator _coordinator;

  Future<BackupViewData> run(
    BackupViewData initial, {
    required Future<BackupViewData>? pendingRefresh,
    required BackupStageCallback onStage,
  }) async {
    var active = initial;
    BackupArchive? archive;
    try {
      if (pendingRefresh != null) active = await pendingRefresh;
      active = await _coordinator.ensureAuthenticated(active);
      if (active.preferences.includeImages) {
        onStage(active, BackupProgressFormatter.preparingArchive);
        await LegacyImageCompressor.compressIfNeededOnce(
          activeImageNames: _archiveService.collectActiveImageNames(),
        );
      }
      onStage(active, BackupProgressFormatter.preparingArchive);
      archive = await _archiveService.export(
        includeImages: active.preferences.includeImages,
      );
      final totalBytes = await archive.zipFile.length();
      onStage(
        active,
        BackupProgressFormatter.formatUpload(0, totalBytes),
        progress: BackupProgressFormatter.computeRatio(0, totalBytes),
      );
      final saved = await _driveService.uploadBackup(
        archive.zipFile,
        archive.memberCount,
        interactive: true,
        onProgress: (transferred, total) => onStage(
          active,
          BackupProgressFormatter.formatUpload(transferred, total),
          progress: BackupProgressFormatter.computeRatio(transferred, total),
        ),
      );
      return await _coordinator.recordUploadedBackup(
        active,
        saved: saved,
        memberCount: archive.memberCount,
      );
    } finally {
      await _archiveService.deleteTempFile(archive?.zipFile);
    }
  }
}
