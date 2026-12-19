import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:weider/core/extension/localization_on_string.dart';
import 'package:weider/core/extension/text_style_on_context.dart';
import 'package:weider/core/extension/with_color_on_text_style.dart';
import 'package:weider/core/theme/app_colors.dart';
import 'package:weider/core/theme/app_layout.dart';
import 'package:weider/features/sync/data/sync_coordinator.dart';

class SyncSummaryCard extends StatelessWidget {
  final SyncSummary summary;
  final VoidCallback onDone;

  const SyncSummaryCard({
    super.key,
    required this.summary,
    required this.onDone,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.all(AppLayout.lg),
          decoration: BoxDecoration(
            color: AppColors.surfaceLow,
            borderRadius: BorderRadius.circular(AppLayout.radiusLg),
            border: Border.all(color: AppColors.neutralBorder),
          ),
          child: Column(
            children: [
              const Icon(
                Icons.check_circle_rounded,
                color: AppColors.primary,
                size: 56,
              ),
              const Gap(AppLayout.md),
              Text(
                context.l10n.syncCompletedTitle,
                style: context.semiB20.withColor(AppColors.white),
              ),
              const Gap(AppLayout.lg),
              Wrap(
                spacing: AppLayout.md,
                runSpacing: AppLayout.md,
                alignment: WrapAlignment.center,
                children: [
                  _SummaryChip(
                    label: context.l10n.syncAddedCount,
                    value: summary.added,
                    color: AppColors.primary,
                  ),
                  _SummaryChip(
                    label: context.l10n.syncUpdatedCount,
                    value: summary.updated,
                    color: AppColors.statusBlue,
                  ),
                  _SummaryChip(
                    label: context.l10n.syncDeletedCount,
                    value: summary.deleted,
                    color: AppColors.statusOrange,
                  ),
                  _SummaryChip(
                    label: context.l10n.syncImagesCount,
                    value: summary.imagesSynced,
                    color: AppColors.primaryLighter,
                  ),
                ],
              ),
            ],
          ),
        ),
        const Gap(AppLayout.xl),
        ElevatedButton(
          onPressed: onDone,
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primary,
            foregroundColor: AppColors.primaryDark,
            padding: const EdgeInsets.symmetric(vertical: AppLayout.md),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppLayout.radiusMd),
            ),
          ),
          child: Text(
            context.l10n.syncDone,
            style: context.semiB16.withColor(AppColors.primaryDark),
          ),
        ),
      ],
    );
  }
}

class _SummaryChip extends StatelessWidget {
  final String label;
  final int value;
  final Color color;

  const _SummaryChip({
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 112,
      padding: const EdgeInsets.symmetric(
        horizontal: AppLayout.md,
        vertical: AppLayout.sm,
      ),
      decoration: BoxDecoration(
        color: AppColors.surfaceVariant,
        borderRadius: BorderRadius.circular(AppLayout.radiusMd),
        border: Border.all(color: AppColors.neutralBorder),
      ),
      child: Column(
        children: [
          Text('$value', style: context.semiB20.withColor(color)),
          const Gap(AppLayout.xs),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: context.reg12.withColor(AppColors.primaryLighter),
          ),
        ],
      ),
    );
  }
}
