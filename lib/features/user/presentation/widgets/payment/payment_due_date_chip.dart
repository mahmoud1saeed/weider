import 'package:flutter/material.dart';
import 'package:weider/core/extension/extension_on_date_time.dart';
import 'package:weider/core/extension/localization_on_string.dart';
import 'package:weider/core/theme/app_colors.dart';

/// Strictly optional due-date picker chip with a clear (`X`) button.
class PaymentDueDateChip extends StatelessWidget {
  const PaymentDueDateChip({
    super.key,
    required this.dueDate,
    required this.onChanged,
  });

  final DateTime? dueDate;
  final ValueChanged<DateTime?> onChanged;

  Future<void> _pick(BuildContext context) async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      firstDate: now.subtract(const Duration(days: 365)),
      lastDate: now.add(const Duration(days: 365 * 2)),
      initialDate: dueDate ?? now.add(const Duration(days: 7)),
    );
    if (!context.mounted || picked == null) return;
    onChanged(picked);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return InputChip(
      avatar: const Icon(Icons.event_outlined, size: 18),
      label: Text(
        dueDate == null
            ? l10n.dueDateOptional
            : l10n.dueDateLabel(dueDate!.toFullYearMonthDay),
      ),
      selected: dueDate != null,
      selectedColor: AppColors.oliveOpacity50,
      backgroundColor: AppColors.surfaceVariant,
      side: const BorderSide(color: AppColors.neutralBorder),
      onPressed: () => _pick(context),
      onDeleted: dueDate == null ? null : () => onChanged(null),
      deleteIcon: const Icon(Icons.close, size: 16),
    );
  }
}
