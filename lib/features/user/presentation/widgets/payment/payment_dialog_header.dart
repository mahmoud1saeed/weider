import 'package:flutter/material.dart';
import 'package:weider/core/extension/localization_on_string.dart';
import 'package:weider/core/extension/text_style_on_context.dart';
import 'package:weider/core/extension/with_color_on_text_style.dart';
import 'package:weider/core/theme/app_colors.dart';
import 'package:weider/core/theme/app_layout.dart';
import 'package:weider/features/user/data/models/subscription_model/subscription_model.dart';
import 'package:weider/features/user/presentation/widgets/payment/payment_status_badge.dart';

/// Summary row + optional quick "Pay Remaining" button for payment dialog.
class PaymentDialogHeader extends StatelessWidget {
  const PaymentDialogHeader({
    super.key,
    required this.subscription,
    required this.onPayRemaining,
  });

  final SubscriptionModel subscription;
  final VoidCallback onPayRemaining;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final remainingStr = PaymentStatusBadge.formatAmount(
      subscription.remainingAmount,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppLayout.md,
      children: [
        Text(
          l10n.recordPayment,
          style: context.semiB20.withColor(AppColors.white),
        ),
        Wrap(
          spacing: AppLayout.sm,
          runSpacing: AppLayout.xs,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(
              '${l10n.paidLabel}: ${PaymentStatusBadge.formatAmount(subscription.amountPaid)} / ${PaymentStatusBadge.formatAmount(subscription.price)}',
              style: context.med14.withColor(AppColors.primaryLighter),
            ),
            PaymentStatusBadge(
              remainingAmount: subscription.remainingAmount,
              advanceBalance: subscription.advanceBalance,
            ),
          ],
        ),
        if (subscription.remainingAmount > 0)
          OutlinedButton.icon(
            onPressed: onPayRemaining,
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.primary,
              side: const BorderSide(color: AppColors.olive),
            ),
            icon: const Icon(Icons.bolt_outlined, size: 18),
            label: Text(l10n.payRemaining(remainingStr)),
          ),
      ],
    );
  }
}
