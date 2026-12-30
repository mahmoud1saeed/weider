import 'package:flutter/material.dart';
import 'package:weider/core/theme/app_colors.dart';
import 'package:weider/core/theme/app_layout.dart';
import 'package:weider/features/cloud_backup/domain/entities/backup_snapshot.dart';
import 'package:weider/features/cloud_backup/presentation/widgets/backup_cached_snapshot_card.dart';
import 'package:weider/features/cloud_backup/presentation/widgets/backup_snapshot_tile.dart';

class BackupSnapshotsSection extends StatelessWidget {
  const BackupSnapshotsSection({
    super.key,
    required this.isSignedIn,
    required this.isRefreshing,
    required this.isBusy,
    required this.snapshots,
    required this.cachedLastBackupTime,
    required this.cachedLastBackupSizeBytes,
    required this.restoringId,
    required this.onRestore,
  });

  final bool isSignedIn;
  final bool isRefreshing;
  final bool isBusy;
  final List<BackupSnapshot> snapshots;
  final DateTime? cachedLastBackupTime;
  final int? cachedLastBackupSizeBytes;
  final String? restoringId;
  final ValueChanged<BackupSnapshot> onRestore;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text(
          'النسخة الاحتياطية على Google Drive',
          style: TextStyle(
            color: AppColors.white,
            fontSize: 15,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: AppLayout.sm),
        if (!isSignedIn)
          const Text(
            'سجّل الدخول لعرض النسخ الاحتياطية المحفوظة.',
            style: TextStyle(color: AppColors.gray),
          )
        else if (snapshots.isNotEmpty)
          for (final snapshot in snapshots) ...[
            BackupSnapshotTile(
              snapshot: snapshot,
              isRestoring: restoringId == snapshot.id,
              isBusy: isBusy,
              onRestore: () => onRestore(snapshot),
            ),
            const SizedBox(height: AppLayout.sm),
          ]
        else if (cachedLastBackupTime != null)
          BackupCachedSnapshotCard(
            lastBackupTime: cachedLastBackupTime!,
            sizeBytes: cachedLastBackupSizeBytes,
          )
        else if (isRefreshing)
          const Text(
            'جارٍ التحقق من النسخة السحابية...',
            style: TextStyle(color: AppColors.gray),
          )
        else
          const Text(
            'لا توجد نسخ احتياطية محفوظة بعد.',
            style: TextStyle(color: AppColors.gray),
          ),
      ],
    );
  }
}
