import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:weider/core/extension/localization_on_string.dart';
import 'package:weider/core/extension/text_style_on_context.dart';
import 'package:weider/core/extension/with_color_on_text_style.dart';
import 'package:weider/core/theme/app_colors.dart';
import 'package:weider/core/theme/app_layout.dart';
import 'package:weider/features/user/data/models/subscription_model/subscription_model.dart';
import 'package:weider/features/user/presentation/widgets/payment/payment_dialog_header.dart';
import 'package:weider/features/user/presentation/widgets/payment/payment_status_badge.dart';

typedef SavePaymentCallback =
    Future<bool> Function(double amount, String? note);

Future<bool?> showRecordPaymentDialog({
  required BuildContext context,
  required SubscriptionModel subscription,
  required SavePaymentCallback onSave,
}) => showDialog<bool>(
  context: context,
  builder: (_) =>
      RecordPaymentDialog(subscription: subscription, onSave: onSave),
);

class RecordPaymentDialog extends StatefulWidget {
  const RecordPaymentDialog({
    super.key,
    required this.subscription,
    required this.onSave,
  });

  final SubscriptionModel subscription;
  final SavePaymentCallback onSave;

  @override
  State<RecordPaymentDialog> createState() => _RecordPaymentDialogState();
}

class _RecordPaymentDialogState extends State<RecordPaymentDialog> {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  final _noteController = TextEditingController();
  bool _saving = false;

  @override
  void dispose() {
    _amountController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  InputDecoration _inputDecoration(String label) => InputDecoration(
    labelText: label,
    filled: true,
    fillColor: AppColors.surfaceLowest,
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppLayout.radiusMd),
    ),
  );

  Future<void> _submit() async {
    if (_saving || !(_formKey.currentState?.validate() ?? false)) return;
    final amount = double.parse(_amountController.text.trim());
    final note = _noteController.text.trim();
    setState(() => _saving = true);
    final ok = await widget.onSave(amount, note.isEmpty ? null : note);
    if (!mounted) return;
    setState(() => _saving = false);
    if (ok) Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final remainingStr = PaymentStatusBadge.formatAmount(
      widget.subscription.remainingAmount,
    );

    return Dialog(
      backgroundColor: AppColors.surfaceLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppLayout.radiusLg),
        side: const BorderSide(color: AppColors.neutralBorder),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: AppLayout.maxContentWidth),
        child: SingleChildScrollView(
          padding: const EdgeInsetsDirectional.all(AppLayout.xl),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: AppLayout.md,
              children: [
                PaymentDialogHeader(
                  subscription: widget.subscription,
                  onPayRemaining: () => _amountController.text = remainingStr,
                ),
                TextFormField(
                  controller: _amountController,
                  autofocus: true,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  style: context.reg16.withColor(AppColors.white),
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(
                      RegExp(r'^\d*\.?\d{0,2}'),
                    ),
                  ],
                  decoration: _inputDecoration(l10n.paymentAmount),
                  validator: (v) {
                    final parsed = double.tryParse(v?.trim() ?? '');
                    return (parsed == null || parsed <= 0)
                        ? l10n.paymentAmountValidation
                        : null;
                  },
                ),
                TextFormField(
                  controller: _noteController,
                  style: context.med14.withColor(AppColors.white),
                  decoration: _inputDecoration(l10n.paymentNoteOptional),
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  spacing: AppLayout.sm,
                  children: [
                    TextButton(
                      onPressed: _saving ? null : () => Navigator.pop(context),
                      child: Text(l10n.cancel),
                    ),
                    FilledButton(
                      onPressed: _saving ? null : _submit,
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: AppColors.primaryDark,
                      ),
                      child: _saving
                          ? const SizedBox.square(
                              dimension: 16,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : Text(l10n.save),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
