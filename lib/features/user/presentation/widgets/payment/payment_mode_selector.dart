import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:weider/core/extension/localization_on_string.dart';
import 'package:weider/core/extension/text_style_on_context.dart';
import 'package:weider/core/extension/with_color_on_text_style.dart';
import 'package:weider/core/theme/app_colors.dart';
import 'package:weider/core/theme/app_layout.dart';
import 'package:weider/features/user/domain/services/payment_mode.dart';
import 'package:weider/features/user/presentation/widgets/payment/payment_due_date_chip.dart';

class PaymentModeSelector extends StatefulWidget {
  const PaymentModeSelector({
    super.key,
    required this.mode,
    required this.onModeChanged,
    required this.onAmountPaidChanged,
    required this.onDueDateChanged,
    this.initialAmountPaid,
    this.paymentDueDate,
  });

  final PaymentMode mode;
  final double? initialAmountPaid;
  final DateTime? paymentDueDate;
  final ValueChanged<PaymentMode> onModeChanged;
  final ValueChanged<double?> onAmountPaidChanged;
  final ValueChanged<DateTime?> onDueDateChanged;

  @override
  State<PaymentModeSelector> createState() => _PaymentModeSelectorState();
}

class _PaymentModeSelectorState extends State<PaymentModeSelector> {
  late final TextEditingController _amountController;

  @override
  void initState() {
    super.initState();
    final init = widget.initialAmountPaid;
    _amountController = TextEditingController(
      text: init == null
          ? ''
          : (init == init.roundToDouble() ? '${init.toInt()}' : '$init'),
    );
  }

  @override
  void didUpdateWidget(covariant PaymentModeSelector oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.mode != PaymentMode.partial &&
        _amountController.text.isNotEmpty) {
      _amountController.clear();
    }
  }

  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final options = [
      (PaymentMode.full, l10n.paymentFull),
      (PaymentMode.partial, l10n.paymentPartialAdvance),
      (PaymentMode.deferred, l10n.paymentDeferred),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: AppLayout.md,
      children: [
        Text(
          l10n.paymentModeLabel,
          style: context.med14.withColor(AppColors.primaryLighter),
        ),
        Wrap(
          spacing: AppLayout.sm,
          runSpacing: AppLayout.sm,
          children: [
            for (final (value, label) in options)
              ChoiceChip(
                label: Text(
                  label,
                  style: context.med14.withColor(
                    widget.mode == value
                        ? AppColors.primaryDark
                        : AppColors.lightGray,
                  ),
                ),
                selected: widget.mode == value,
                showCheckmark: false,
                selectedColor: AppColors.primary,
                backgroundColor: AppColors.surfaceVariant,
                side: BorderSide(
                  color: widget.mode == value
                      ? AppColors.primary
                      : AppColors.neutralBorder,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppLayout.radiusPill),
                ),
                onSelected: (_) => widget.onModeChanged(value),
              ),
          ],
        ),
        if (widget.mode == PaymentMode.partial)
          TextFormField(
            controller: _amountController,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            style: context.reg16.withColor(AppColors.white),
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,2}')),
            ],
            decoration: InputDecoration(
              labelText: l10n.amountPaid,
              hintText: l10n.amountPaidHint,
              filled: true,
              fillColor: AppColors.surfaceLowest,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AppLayout.radiusMd),
              ),
            ),
            validator: (value) {
              final raw = value?.trim() ?? '';
              if (raw.isEmpty) return null;
              final parsed = double.tryParse(raw);
              return (parsed == null || parsed < 0)
                  ? l10n.amountPaidValidation
                  : null;
            },
            onChanged: (v) =>
                widget.onAmountPaidChanged(double.tryParse(v.trim())),
          ),
        if (widget.mode != PaymentMode.full)
          PaymentDueDateChip(
            dueDate: widget.paymentDueDate,
            onChanged: widget.onDueDateChanged,
          ),
      ],
    );
  }
}
