import 'package:flutter/material.dart';
import 'package:weider/core/theme/app_colors.dart';
import 'package:weider/core/theme/app_layout.dart';

class BackupAccountCard extends StatelessWidget {
  const BackupAccountCard({
    super.key,
    required this.email,
    required this.isBusy,
    required this.onSignIn,
    required this.onSignOut,
  });

  final String? email;
  final bool isBusy;
  final VoidCallback onSignIn;
  final VoidCallback onSignOut;

  @override
  Widget build(BuildContext context) {
    final isSignedIn = email != null && email!.isNotEmpty;

    return Card(
      color: AppColors.surfaceLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppLayout.radiusMd),
        side: const BorderSide(color: AppColors.neutralBorder),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppLayout.lg),
        child: Row(
          children: [
            CircleAvatar(
              backgroundColor: AppColors.primaryOpacity10,
              child: Icon(
                isSignedIn ? Icons.cloud_done_rounded : Icons.cloud_off_rounded,
                color: isSignedIn ? AppColors.primary : AppColors.lightGray,
              ),
            ),
            const SizedBox(width: AppLayout.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    isSignedIn
                        ? 'حساب Google مرتبط'
                        : 'غير متصل بـ Google Drive',
                    style: const TextStyle(
                      color: AppColors.white,
                      fontWeight: FontWeight.w600,
                      fontSize: 15,
                    ),
                  ),
                  const SizedBox(height: AppLayout.xs),
                  Text(
                    isSignedIn
                        ? email!
                        : 'سجّل الدخول لحفظ نسخ احتياطية آمنة على السحابة.',
                    style: const TextStyle(
                      color: AppColors.lightGray,
                      fontSize: 13,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            const SizedBox(width: AppLayout.sm),
            if (isSignedIn)
              TextButton(
                onPressed: isBusy ? null : onSignOut,
                child: const Text(
                  'خروج',
                  style: TextStyle(color: AppColors.statusOrange),
                ),
              )
            else
              FilledButton(
                onPressed: isBusy ? null : onSignIn,
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: AppColors.primaryDark,
                ),
                child: const Text('دخول'),
              ),
          ],
        ),
      ),
    );
  }
}
