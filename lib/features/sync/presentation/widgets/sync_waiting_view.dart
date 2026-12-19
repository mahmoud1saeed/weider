import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:weider/core/extension/localization_on_string.dart';
import 'package:weider/core/extension/text_style_on_context.dart';
import 'package:weider/core/extension/with_color_on_text_style.dart';
import 'package:weider/core/theme/app_colors.dart';
import 'package:weider/core/theme/app_layout.dart';

class SyncWaitingView extends StatelessWidget {
  final String title;
  final String subtitle;
  final VoidCallback onStop;

  const SyncWaitingView({
    super.key,
    required this.title,
    required this.subtitle,
    required this.onStop,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Center(
          child: CircularProgressIndicator(color: AppColors.primary),
        ),
        const Gap(AppLayout.xl),
        Text(
          title,
          textAlign: TextAlign.center,
          style: context.semiB18.withColor(AppColors.white),
        ),
        const Gap(AppLayout.sm),
        Text(
          subtitle,
          textAlign: TextAlign.center,
          style: context.med14.withColor(AppColors.primaryLighter),
        ),
        const Gap(AppLayout.xl),
        OutlinedButton(
          onPressed: onStop,
          style: OutlinedButton.styleFrom(
            foregroundColor: AppColors.white,
            side: const BorderSide(color: AppColors.neutralBorder),
            padding: const EdgeInsets.symmetric(vertical: AppLayout.md),
          ),
          child: Text(context.l10n.stopWaiting),
        ),
      ],
    );
  }
}
