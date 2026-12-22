import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:weider/core/extension/localization_on_string.dart';
import 'package:weider/core/extension/text_style_on_context.dart';
import 'package:weider/core/extension/with_color_on_text_style.dart';
import 'package:weider/core/theme/app_colors.dart';
import 'package:weider/core/theme/app_layout.dart';

class ReminderSettingsControls extends StatelessWidget {
  const ReminderSettingsControls({
    super.key,
    required this.selectedTime,
    required this.dailySummaryEnabled,
    required this.saving,
    required this.onPickTime,
    required this.onToggleDailySummary,
    required this.onSave,
  });

  final TimeOfDay selectedTime;
  final bool dailySummaryEnabled;
  final bool saving;
  final VoidCallback onPickTime;
  final ValueChanged<bool> onToggleDailySummary;
  final VoidCallback onSave;

  @override
  Widget build(BuildContext context) {
    final tileShape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(AppLayout.radiusMd),
      side: const BorderSide(color: AppColors.neutralBorder),
    );

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Center(
          child: Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: AppColors.neutralBorder,
              borderRadius: BorderRadius.circular(AppLayout.radiusPill),
            ),
          ),
        ),
        const Gap(AppLayout.lg),
        Text(
          context.l10n.reminderSettings,
          style: context.semiB20.withColor(AppColors.white),
        ),
        const Gap(AppLayout.lg),
        ListTile(
          contentPadding: const EdgeInsetsDirectional.symmetric(
            horizontal: AppLayout.md,
            vertical: AppLayout.xs,
          ),
          shape: tileShape,
          tileColor: AppColors.surfaceVariant,
          leading: const Icon(Icons.schedule_rounded, color: AppColors.primary),
          title: Text(
            context.l10n.reminderTime,
            style: context.semiB14.withColor(AppColors.white),
          ),
          trailing: Text(
            selectedTime.format(context),
            style: context.semiB16.withColor(AppColors.primary),
          ),
          onTap: onPickTime,
        ),
        const Gap(AppLayout.md),
        SwitchListTile(
          contentPadding: const EdgeInsetsDirectional.symmetric(
            horizontal: AppLayout.md,
            vertical: AppLayout.xs,
          ),
          shape: tileShape,
          tileColor: AppColors.surfaceVariant,
          activeThumbColor: AppColors.primaryDark,
          activeTrackColor: AppColors.primary,
          title: Text(
            context.l10n.dailySummaryReminder,
            style: context.semiB14.withColor(AppColors.white),
          ),
          subtitle: Text(
            context.l10n.dailySummarySubtitle,
            style: context.reg12.withColor(AppColors.primaryLighter),
          ),
          value: dailySummaryEnabled,
          onChanged: onToggleDailySummary,
        ),
        const Gap(AppLayout.xl),
        ElevatedButton(
          onPressed: saving ? null : onSave,
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primary,
            foregroundColor: AppColors.primaryDark,
            padding: const EdgeInsets.symmetric(vertical: AppLayout.md),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppLayout.radiusMd),
            ),
          ),
          child: Text(
            context.l10n.save,
            style: context.semiB16.withColor(AppColors.primaryDark),
          ),
        ),
      ],
    );
  }
}
