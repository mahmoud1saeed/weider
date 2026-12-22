import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:weider/core/extension/localization_on_string.dart';
import 'package:weider/core/extension/text_style_on_context.dart';
import 'package:weider/core/extension/with_color_on_text_style.dart';
import 'package:weider/core/theme/app_colors.dart';
import 'package:weider/core/theme/app_layout.dart';

class SyncStatusCard extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String title;
  final String subtitle;

  const SyncStatusCard({
    super.key,
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppLayout.lg),
      decoration: BoxDecoration(
        color: AppColors.surfaceLow,
        borderRadius: BorderRadius.circular(AppLayout.radiusLg),
        border: Border.all(color: AppColors.neutralBorder),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: iconColor, size: 48),
          const Gap(AppLayout.md),
          Text(title, style: context.semiB18.withColor(AppColors.white)),
          const Gap(AppLayout.sm),
          Text(
            subtitle,
            textAlign: TextAlign.center,
            style: context.med14.withColor(AppColors.primaryLighter),
          ),
        ],
      ),
    );
  }
}

class SyncErrorView extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const SyncErrorView({
    super.key,
    required this.message,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SyncStatusCard(
          icon: Icons.error_outline_rounded,
          iconColor: AppColors.errorLight,
          title: context.l10n.nearbySync,
          subtitle: message,
        ),
        const Gap(AppLayout.xl),
        ElevatedButton(
          onPressed: onRetry,
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primary,
            foregroundColor: AppColors.primaryDark,
            padding: const EdgeInsets.symmetric(vertical: AppLayout.md),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppLayout.radiusMd),
            ),
          ),
          child: Text(
            context.l10n.syncRetry,
            style: context.semiB16.withColor(AppColors.primaryDark),
          ),
        ),
      ],
    );
  }
}
