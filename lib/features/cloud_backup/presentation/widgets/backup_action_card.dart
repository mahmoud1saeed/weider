import 'package:flutter/material.dart';
import 'package:weider/core/theme/app_colors.dart';
import 'package:weider/core/theme/app_layout.dart';
import 'package:weider/features/cloud_backup/presentation/widgets/backup_formatters.dart';
import 'package:weider/features/cloud_backup/presentation/widgets/backup_progress_panel.dart';

class BackupActionCard extends StatelessWidget {
  const BackupActionCard({
    super.key,
    required this.isSignedIn,
    required this.isBackingUp,
    required this.isBusy,
    required this.lastBackupAt,
    this.lastBackupSizeBytes,
    this.statusLabel,
    this.progress,
    required this.currentMemberCount,
    required this.onBackupPressed,
  });

  final bool isSignedIn;
  final bool isBackingUp;
  final bool isBusy;
  final DateTime? lastBackupAt;
  final int? lastBackupSizeBytes;
  final String? statusLabel;
  final double? progress;
  final int currentMemberCount;
  final VoidCallback onBackupPressed;

  @override
  Widget build(BuildContext context) {
    final sizeSuffix = lastBackupSizeBytes == null
        ? ''
        : ' • ${BackupFormatters.formatSize(lastBackupSizeBytes!)}';

    return Card(
      color: AppColors.surfaceLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppLayout.radiusMd),
        side: const BorderSide(color: AppColors.neutralBorder),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppLayout.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                const Icon(
                  Icons.history_rounded,
                  color: AppColors.lightGray,
                  size: 20,
                ),
                const SizedBox(width: AppLayout.sm),
                Expanded(
                  child: Text(
                    'آخر نسخة احتياطية: ${BackupFormatters.formatDateTime(lastBackupAt)}$sizeSuffix',
                    style: const TextStyle(
                      color: AppColors.lightGray,
                      fontSize: 13,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppLayout.xs),
            Text(
              'عدد الأعضاء الحاليين: $currentMemberCount',
              style: const TextStyle(color: AppColors.gray, fontSize: 12),
            ),
            const SizedBox(height: AppLayout.lg),
            if (isBackingUp)
              BackupProgressPanel(
                statusLabel: statusLabel ?? 'جاري تجهيز وضغط النسخة...',
                progress: progress,
              )
            else
              FilledButton.icon(
                onPressed: (!isSignedIn || isBusy) ? null : onBackupPressed,
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: AppColors.primaryDark,
                  disabledBackgroundColor: AppColors.surfaceBright,
                  disabledForegroundColor: AppColors.gray,
                  padding: const EdgeInsets.symmetric(vertical: AppLayout.md),
                ),
                icon: const Icon(Icons.cloud_upload_rounded),
                label: const Text(
                  'نسخ احتياطي الآن',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
