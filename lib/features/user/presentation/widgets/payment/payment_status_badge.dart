import 'package:flutter/material.dart';
import 'package:weider/core/extension/localization_on_string.dart';
import 'package:weider/core/extension/text_style_on_context.dart';
import 'package:weider/core/theme/app_colors.dart';
import 'package:weider/core/theme/app_layout.dart';

/// Compact tinted badge showing remaining balance or advance credit.
/// Hidden when both values are zero to keep cards uncluttered.
class PaymentStatusBadge extends StatelessWidget {
  const PaymentStatusBadge({
    super.key,
    required this.remainingAmount,
    this.advanceBalance = 0,
  });

  final double remainingAmount;
  final double advanceBalance;

  static String formatAmount(double amount) {
    if (amount == amount.roundToDouble()) {
      return amount.toInt().toString();
    }
    return amount.toStringAsFixed(2);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final bool hasRemaining = remainingAmount > 0;
    final bool hasAdvance = !hasRemaining && advanceBalance > 0;
    if (!hasRemaining && !hasAdvance) {
      return const SizedBox.shrink();
    }

    final Color tint = hasRemaining
        ? AppColors.statusOrange
        : AppColors.primary;
    final String label = hasRemaining
        ? l10n.remainingBalanceBadge(formatAmount(remainingAmount))
        : l10n.advanceCreditBadge(formatAmount(advanceBalance));

    return Container(
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: AppLayout.sm,
        vertical: 4,
      ),
      decoration: BoxDecoration(
        color: tint.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(AppLayout.radiusPill),
        border: Border.all(color: tint.withValues(alpha: 0.45), width: 0.8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 4,
        children: [
          Icon(
            hasRemaining ? Icons.payments_outlined : Icons.savings_outlined,
            size: 13,
            color: tint,
          ),
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: context.med12.copyWith(color: tint),
            ),
          ),
        ],
      ),
    );
  }
}
