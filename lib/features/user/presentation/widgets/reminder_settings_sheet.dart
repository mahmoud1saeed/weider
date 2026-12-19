import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:weider/core/extension/localization_on_string.dart';
import 'package:weider/core/managers/shared_pref_manager.dart';
import 'package:weider/core/theme/app_colors.dart';
import 'package:weider/core/theme/app_layout.dart';
import 'package:weider/core/utils/custom_snack_bar.dart';
import 'package:weider/features/user/presentation/controllers/user_cubit/user_cubit.dart';
import 'package:weider/features/user/presentation/widgets/reminder_settings_controls.dart';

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
    setState(() => _selectedTime = picked);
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
              : ReminderSettingsControls(
                  selectedTime: _selectedTime,
                  dailySummaryEnabled: _dailySummaryEnabled,
                  saving: _saving,
                  onPickTime: _pickTime,
                  onToggleDailySummary: (value) {
                    setState(() => _dailySummaryEnabled = value);
                  },
                  onSave: _save,
                ),
        ),
      ),
    );
  }
}
