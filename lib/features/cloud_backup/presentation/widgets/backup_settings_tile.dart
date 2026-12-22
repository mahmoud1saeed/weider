import 'package:flutter/material.dart';
import 'package:weider/core/routes.dart';
import 'package:weider/core/theme/app_colors.dart';
import 'package:weider/core/theme/app_layout.dart';

class BackupSettingsTile extends StatelessWidget {
  const BackupSettingsTile({super.key});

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
          Icons.cloud_upload_outlined,
          color: AppColors.primary,
        ),
        title: const Text(
          'النسخ الاحتياطي (Google Drive)',
          style: TextStyle(color: AppColors.white),
        ),
        subtitle: const Text(
          'نسخ تلقائي واستعادة البيانات والصور',
          style: TextStyle(color: AppColors.lightGray),
        ),
        trailing: const Icon(
          Icons.chevron_left_rounded,
          color: AppColors.lightGray,
        ),
        onTap: () => Navigator.of(context).pushNamed(ScreensName.cloudBackup),
      ),
    );
  }
}
