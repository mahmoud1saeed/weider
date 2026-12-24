import 'package:flutter/material.dart';
import 'package:weider/core/theme/app_colors.dart';
import 'package:weider/core/theme/app_layout.dart';

class BackupOptionsCard extends StatelessWidget {
  const BackupOptionsCard({
    super.key,
    required this.autoBackupEnabled,
    required this.includeImages,
    required this.onAutoBackupChanged,
    required this.onIncludeImagesChanged,
  });

  final bool autoBackupEnabled;
  final bool includeImages;
  final ValueChanged<bool> onAutoBackupChanged;
  final ValueChanged<bool> onIncludeImagesChanged;

  @override
  Widget build(BuildContext context) {
    return Card(
      color: AppColors.surfaceLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppLayout.radiusMd),
        side: const BorderSide(color: AppColors.neutralBorder),
      ),
      child: Column(
        children: [
          SwitchListTile(
            value: autoBackupEnabled,
            activeThumbColor: AppColors.primary,
            onChanged: onAutoBackupChanged,
            secondary: const Icon(
              Icons.schedule_rounded,
              color: AppColors.primary,
            ),
            title: const Text(
              'نسخ تلقائي يومي',
              style: TextStyle(color: AppColors.white),
            ),
            subtitle: const Text(
              'يعمل تلقائياً مرة كل 24 ساعة عند توفر الإنترنت.',
              style: TextStyle(color: AppColors.lightGray, fontSize: 12),
            ),
          ),
          const Divider(height: 1, color: AppColors.neutralBorder),
          SwitchListTile(
            value: includeImages,
            activeThumbColor: AppColors.primary,
            onChanged: onIncludeImagesChanged,
            secondary: const Icon(
              Icons.photo_library_outlined,
              color: AppColors.primary,
            ),
            title: const Text(
              'تضمين صور الأعضاء',
              style: TextStyle(color: AppColors.white),
            ),
            subtitle: const Text(
              'يزيد حجم النسخة الاحتياطية عند التفعيل.',
              style: TextStyle(color: AppColors.lightGray, fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }
}
