import 'package:flutter/material.dart';
import 'package:weider/core/theme/app_colors.dart';
import 'package:weider/core/theme/app_layout.dart';

class UpdateVersionBadge extends StatelessWidget {
  const UpdateVersionBadge({super.key, required this.version});

  final String version;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppLayout.sm,
        vertical: AppLayout.xs,
      ),
      decoration: BoxDecoration(
        color: AppColors.primaryOpacity20,
        borderRadius: BorderRadius.circular(AppLayout.radiusPill),
        border: Border.all(color: AppColors.primary),
      ),
      child: Text(
        'v$version',
        textDirection: TextDirection.ltr,
        style: const TextStyle(
          color: AppColors.primary,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class UpdateStatusSection extends StatelessWidget {
  const UpdateStatusSection({
    super.key,
    required this.isDownloading,
    required this.isInstalling,
    required this.progress,
    this.errorMessage,
  });

  final bool isDownloading;
  final bool isInstalling;
  final double progress;
  final String? errorMessage;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (isDownloading) ...[
          const SizedBox(height: AppLayout.lg),
          LinearProgressIndicator(
            value: progress > 0 ? progress : null,
            minHeight: 8,
            borderRadius: BorderRadius.circular(AppLayout.xs),
            backgroundColor: AppColors.surfaceBright,
            color: AppColors.primary,
          ),
          const SizedBox(height: AppLayout.sm),
          Text(
            progress > 0
                ? 'جارٍ التحميل... ${(progress * 100).round()}%'
                : 'جارٍ تجهيز التحميل...',
            textAlign: TextAlign.center,
            style: const TextStyle(color: AppColors.primaryLighter),
          ),
        ],
        if (isInstalling) ...[
          const SizedBox(height: AppLayout.lg),
          const Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: AppColors.primary,
                ),
              ),
              SizedBox(width: AppLayout.sm),
              Text(
                'جارٍ فتح مثبت التحديث...',
                style: TextStyle(color: AppColors.primaryLighter),
              ),
            ],
          ),
        ],
        if (errorMessage != null) ...[
          const SizedBox(height: AppLayout.md),
          Container(
            padding: const EdgeInsets.all(AppLayout.sm),
            decoration: BoxDecoration(
              color: AppColors.expireColor,
              borderRadius: BorderRadius.circular(AppLayout.radiusSm),
            ),
            child: Text(
              errorMessage!,
              style: const TextStyle(color: AppColors.errorLight),
            ),
          ),
        ],
      ],
    );
  }
}
