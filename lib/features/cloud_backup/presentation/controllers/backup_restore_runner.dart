import 'package:weider/features/cloud_backup/data/services/backup_archive_service.dart';
import 'package:weider/features/cloud_backup/data/services/google_drive_backup_service.dart';
import 'package:weider/features/cloud_backup/domain/entities/backup_snapshot.dart';
import 'package:weider/features/cloud_backup/presentation/controllers/backup_progress_formatter.dart';
import 'package:weider/features/cloud_backup/presentation/controllers/backup_state.dart';

typedef BackupRestoreStageCallback =
    void Function(String status, {double? progress});

class BackupRestoreRunner {
  const BackupRestoreRunner({
    required BackupArchiveService archiveService,
    required GoogleDriveBackupService driveService,
  }) : _archiveService = archiveService,
       _driveService = driveService;

  final BackupArchiveService _archiveService;
  final GoogleDriveBackupService _driveService;

  Future<BackupViewData> run(
    BackupViewData current,
    BackupSnapshot snapshot, {
    BackupRestoreStageCallback? onStage,
  }) async {
    onStage?.call(
      BackupProgressFormatter.formatDownload(0, snapshot.sizeBytes),
      progress: BackupProgressFormatter.computeRatio(0, snapshot.sizeBytes),
    );
    final tempFile = await _driveService.downloadBackupToFile(
      snapshot.id,
      expectedTotalBytes: snapshot.sizeBytes,
      onProgress: (transferred, total) => onStage?.call(
        BackupProgressFormatter.formatDownload(transferred, total),
        progress: BackupProgressFormatter.computeRatio(transferred, total),
      ),
    );
    try {
      onStage?.call(BackupProgressFormatter.restoringData);
      final bytes = await tempFile.readAsBytes();
      final restoredCount = await _archiveService.restore(bytes);
      return current.copyWith(currentMemberCount: restoredCount);
    } finally {
      await _archiveService.deleteTempFile(tempFile);
    }
  }
}
