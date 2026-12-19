import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:weider/core/extension/localization_on_string.dart';
import 'package:weider/core/extension/text_style_on_context.dart';
import 'package:weider/core/extension/with_color_on_text_style.dart';
import 'package:weider/core/theme/app_colors.dart';
import 'package:weider/core/theme/app_layout.dart';
import 'package:weider/features/sync/data/sync_coordinator.dart';

class SyncLoadingStatusView extends StatelessWidget {
  final String title;

  const SyncLoadingStatusView({super.key, required this.title});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const CircularProgressIndicator(color: AppColors.primary),
        const Gap(AppLayout.lg),
        Text(
          title,
          textAlign: TextAlign.center,
          style: context.semiB16.withColor(AppColors.white),
        ),
      ],
    );
  }
}

class SyncProgressView extends StatelessWidget {
  final SyncProgress? progress;

  const SyncProgressView({super.key, required this.progress});

  @override
  Widget build(BuildContext context) {
    final stepText = switch (progress?.step) {
      SyncCoordinatorStep.sendingManifest => context.l10n.syncStepSendingData,
      SyncCoordinatorStep.mergingRecords => context.l10n.syncStepMerging,
      SyncCoordinatorStep.transferringImages =>
        context.l10n.syncStepTransferringImages(
          progress?.imagesReceived ?? 0,
          progress?.imagesExpected ?? 0,
        ),
      SyncCoordinatorStep.completing => context.l10n.syncStepCompleting,
      null => context.l10n.syncingData,
    };

    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const CircularProgressIndicator(color: AppColors.primary),
        const Gap(AppLayout.lg),
        Text(
          context.l10n.syncingData,
          style: context.semiB18.withColor(AppColors.white),
        ),
        const Gap(AppLayout.sm),
        Text(
          stepText,
          textAlign: TextAlign.center,
          style: context.med14.withColor(AppColors.primaryLighter),
        ),
      ],
    );
  }
}
