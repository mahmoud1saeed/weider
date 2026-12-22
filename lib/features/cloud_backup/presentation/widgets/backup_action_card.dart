import 'package:flutter/material.dart';
import 'package:weider/core/theme/app_colors.dart';
import 'package:weider/core/theme/app_layout.dart';
import 'package:weider/features/cloud_backup/presentation/widgets/backup_formatters.dart';

class BackupActionCard extends StatelessWidget {
  const BackupActionCard({
    super.key,
    required this.isSignedIn,
    required this.isBackingUp,
    required this.isBusy,
    required this.lastBackupAt,
    required this.currentMemberCount,
    required this.onBackupPressed,
  });

  final bool isSignedIn;
  final bool isBackingUp;
  final bool isBusy;
  final DateTime? lastBackupAt;
  final int currentMemberCount;
  final VoidCallback onBackupPressed;

  @override
  Widget build(BuildContext context) {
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
                    'آخر نسخة احتياطية: ${BackupFormatters.formatDateTime(lastBackupAt)}',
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
            FilledButton.icon(
              onPressed: (!isSignedIn || isBusy) ? null : onBackupPressed,
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: AppColors.primaryDark,
                padding: const EdgeInsets.symmetric(vertical: AppLayout.md),
              ),
              icon: isBackingUp
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: AppColors.primaryDark,
                      ),
                    )
                  : const Icon(Icons.cloud_upload_rounded),
              label: Text(
                isBackingUp ? 'جارٍ رفع النسخة...' : 'نسخ احتياطي الآن',
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
