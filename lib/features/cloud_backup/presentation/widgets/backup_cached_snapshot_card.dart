import 'package:flutter/material.dart';
import 'package:weider/core/theme/app_colors.dart';
import 'package:weider/core/theme/app_layout.dart';
import 'package:weider/features/cloud_backup/presentation/widgets/backup_formatters.dart';

class BackupCachedSnapshotCard extends StatelessWidget {
  const BackupCachedSnapshotCard({
    super.key,
    required this.lastBackupTime,
    required this.sizeBytes,
  });

  final DateTime lastBackupTime;
  final int? sizeBytes;

  @override
  Widget build(BuildContext context) {
    final sizeLabel = sizeBytes == null
        ? 'محفوظة محليًا'
        : BackupFormatters.formatSize(sizeBytes!);

    return Material(
      color: AppColors.surfaceLow,
      borderRadius: BorderRadius.circular(AppLayout.radiusMd),
      child: ListTile(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppLayout.radiusMd),
          side: const BorderSide(color: AppColors.neutralBorder),
        ),
        leading: const Icon(Icons.archive_outlined, color: AppColors.lightGray),
        title: Text(
          BackupFormatters.formatDateTime(lastBackupTime.toLocal()),
          style: const TextStyle(
            color: AppColors.white,
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
        subtitle: Text(
          sizeLabel,
          style: const TextStyle(color: AppColors.lightGray, fontSize: 12),
        ),
      ),
    );
  }
}
