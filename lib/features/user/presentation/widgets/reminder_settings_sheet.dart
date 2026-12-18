import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';
import 'package:weider/core/extension/localization_on_string.dart';
import 'package:weider/core/extension/text_style_on_context.dart';
import 'package:weider/core/extension/with_color_on_text_style.dart';
import 'package:weider/core/managers/shared_pref_manager.dart';
import 'package:weider/core/theme/app_colors.dart';
import 'package:weider/core/theme/app_layout.dart';
import 'package:weider/core/utils/custom_snack_bar.dart';
import 'package:weider/features/user/presentation/controllers/user_cubit/user_cubit.dart';

Future<void> showReminderSettingsSheet(BuildContext context) async {
  final userCubit = context.read<UserCubit>();
  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.surfaceLow,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(
        top: Radius.circular(AppLayout.radiusPill),
      ),
    ),
    builder: (_) => BlocProvider.value(
      value: userCubit,
      child: const _ReminderSettingsSheet(),
    ),
  );
}

class _ReminderSettingsSheet extends StatefulWidget {
  const _ReminderSettingsSheet();

  @override
  State<_ReminderSettingsSheet> createState() => _ReminderSettingsSheetState();
}

class _ReminderSettingsSheetState extends State<_ReminderSettingsSheet> {
  TimeOfDay _selectedTime = const TimeOfDay(
    hour: SharedPrefManager.defaultReminderHour,
    minute: SharedPrefManager.defaultReminderMinute,
  );
  bool _dailySummaryEnabled = true;
  bool _loading = true;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _loadPrefs();
  }

  Future<void> _loadPrefs() async {
    final results = await Future.wait([
      SharedPrefManager.getReminderTime(),
      SharedPrefManager.getDailySummaryEnabled(),
    ]);
    if (!mounted) return;
    final time = results[0] as ({int hour, int minute});
    final dailyEnabled = results[1] as bool;
    setState(() {
      _selectedTime = TimeOfDay(hour: time.hour, minute: time.minute);
      _dailySummaryEnabled = dailyEnabled;
      _loading = false;
    });
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _selectedTime,
    );
    if (picked == null || !mounted) return;
    setState(() {
      _selectedTime = picked;
    });
  }

  Future<void> _save() async {
    if (_saving) return;
    setState(() => _saving = true);

    final userCubit = context.read<UserCubit>();
    await Future.wait([
      SharedPrefManager.setReminderTime(
        hour: _selectedTime.hour,
        minute: _selectedTime.minute,
      ),
      SharedPrefManager.setDailySummaryEnabled(_dailySummaryEnabled),
    ]);
    await userCubit.rescheduleReminders();

    if (!mounted) return;
    final message = context.l10n.reminderUpdated;
    Navigator.pop(context);
    showCustomSnackBar(context, message, status: SnackBarStatus.success);
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.only(
          left: AppLayout.lg,
          right: AppLayout.lg,
          top: AppLayout.lg,
          bottom: AppLayout.lg + MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: AppLayout.maxContentWidth,
          ),
          child: _loading
              ? const SizedBox(
                  height: 160,
                  child: Center(child: CircularProgressIndicator()),
                )
              : Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Center(
                      child: Container(
                        width: 40,
                        height: 4,
                        decoration: BoxDecoration(
                          color: AppColors.neutralBorder,
                          borderRadius: BorderRadius.circular(
                            AppLayout.radiusPill,
                          ),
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
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppLayout.radiusMd),
                        side: const BorderSide(color: AppColors.neutralBorder),
                      ),
                      tileColor: AppColors.surfaceVariant,
                      leading: const Icon(
                        Icons.schedule_rounded,
                        color: AppColors.primary,
                      ),
                      title: Text(
                        context.l10n.reminderTime,
                        style: context.semiB14.withColor(AppColors.white),
                      ),
                      trailing: Text(
                        _selectedTime.format(context),
                        style: context.semiB16.withColor(AppColors.primary),
                      ),
                      onTap: _pickTime,
                    ),
                    const Gap(AppLayout.md),
                    SwitchListTile(
                      contentPadding: const EdgeInsetsDirectional.symmetric(
                        horizontal: AppLayout.md,
                        vertical: AppLayout.xs,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppLayout.radiusMd),
                        side: const BorderSide(color: AppColors.neutralBorder),
                      ),
                      tileColor: AppColors.surfaceVariant,
                      activeThumbColor: AppColors.primaryDark,
                      activeTrackColor: AppColors.primary,
                      title: Text(
                        context.l10n.dailySummaryReminder,
                        style: context.semiB14.withColor(AppColors.white),
                      ),
                      subtitle: Text(
                        context.l10n.dailySummarySubtitle,
                        style: context.reg12.withColor(
                          AppColors.primaryLighter,
                        ),
                      ),
                      value: _dailySummaryEnabled,
                      onChanged: (value) {
                        setState(() {
                          _dailySummaryEnabled = value;
                        });
                      },
                    ),
                    const Gap(AppLayout.xl),
                    ElevatedButton(
                      onPressed: _saving ? null : _save,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: AppColors.primaryDark,
                        padding: const EdgeInsets.symmetric(
                          vertical: AppLayout.md,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(
                            AppLayout.radiusMd,
                          ),
                        ),
                      ),
                      child: Text(
                        context.l10n.save,
                        style: context.semiB16.withColor(AppColors.primaryDark),
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}
