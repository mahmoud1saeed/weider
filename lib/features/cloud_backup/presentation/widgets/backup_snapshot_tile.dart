import 'package:flutter/material.dart';
import 'package:weider/core/theme/app_colors.dart';
import 'package:weider/core/theme/app_layout.dart';
import 'package:weider/features/cloud_backup/domain/entities/backup_snapshot.dart';
import 'package:weider/features/cloud_backup/presentation/widgets/backup_formatters.dart';

class BackupSnapshotTile extends StatelessWidget {
  const BackupSnapshotTile({
    super.key,
    required this.snapshot,
    required this.isRestoring,
    required this.isBusy,
    required this.onRestore,
  });

  final BackupSnapshot snapshot;
  final bool isRestoring;
  final bool isBusy;
  final VoidCallback onRestore;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surfaceLow,
      borderRadius: BorderRadius.circular(AppLayout.radiusMd),
      child: ListTile(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppLayout.radiusMd),
          side: const BorderSide(color: AppColors.neutralBorder),
        ),
        leading: const Icon(
          Icons.archive_outlined,
          color: AppColors.primary,
        ),
        title: Text(
          BackupFormatters.formatDateTime(snapshot.createdAt),
          style: const TextStyle(
            color: AppColors.white,
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
        subtitle: Text(
          '${snapshot.memberCount} عضو • ${BackupFormatters.formatSize(snapshot.sizeBytes)}',
          style: const TextStyle(color: AppColors.lightGray, fontSize: 12),
        ),
        trailing: isRestoring
            ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: AppColors.primary,
                ),
              )
            : OutlinedButton(
                onPressed: isBusy ? null : onRestore,
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.primary,
                  side: const BorderSide(color: AppColors.primary),
                ),
                child: const Text('استعادة'),
              ),
      ),
    );
  }
}
