import 'package:flutter/material.dart';
import 'package:weider/core/theme/app_colors.dart';

class BackupDialogs {
  BackupDialogs._();

  static Future<bool> confirmSuspiciousBackup(
    BuildContext context, {
    required int currentCount,
    required int? previousCount,
  }) async {
    final reason = currentCount == 0
        ? 'لا يوجد أي أعضاء حالياً (0).'
        : 'انخفض عدد الأعضاء بشكل ملحوظ من $previousCount إلى $currentCount.';
    final result = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppColors.surfaceLow,
        title: const Text(
          'تحذير قبل النسخ الاحتياطي',
          style: TextStyle(color: AppColors.statusOrange),
        ),
        content: Text(
          '$reason\nهل أنت متأكد من المتابعة ورفع هذه النسخة إلى Google Drive؟',
          style: const TextStyle(color: AppColors.lightGray),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('إلغاء'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.statusOrange,
              foregroundColor: AppColors.white,
            ),
            child: const Text('متابعة النسخ'),
          ),
        ],
      ),
    );
    return result ?? false;
  }

  static Future<bool> confirmRestore(BuildContext context) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppColors.surfaceLow,
        title: const Text(
          'تأكيد استعادة النسخة',
          style: TextStyle(color: AppColors.white),
        ),
        content: const Text(
          'سيتم استبدال جميع البيانات المحلية الحالية ببيانات هذه النسخة الاحتياطية. هل تريد المتابعة؟',
          style: TextStyle(color: AppColors.lightGray),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('إلغاء'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: AppColors.primaryDark,
            ),
            child: const Text('استعادة الآن'),
          ),
        ],
      ),
    );
    return result ?? false;
  }
}
