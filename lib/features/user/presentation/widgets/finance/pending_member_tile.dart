import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:weider/core/extension/extension_on_date_time.dart';
import 'package:weider/core/extension/localization_on_string.dart';
import 'package:weider/core/extension/text_style_on_context.dart';
import 'package:weider/core/extension/with_color_on_text_style.dart';
import 'package:weider/core/routes.dart';
import 'package:weider/core/theme/app_colors.dart';
import 'package:weider/core/theme/app_layout.dart';
import 'package:weider/core/utils/custom_snack_bar.dart';
import 'package:weider/features/user/data/models/subscription_model/subscription_model.dart';
import 'package:weider/features/user/data/models/user_model/user_model.dart';
import 'package:weider/features/user/presentation/controllers/user_cubit/user_cubit.dart';
import 'package:weider/features/user/presentation/widgets/finance/finance_summary_grid.dart';
import 'package:weider/features/user/presentation/widgets/payment/payment_status_badge.dart';
import 'package:weider/features/user/presentation/widgets/payment/record_payment_dialog.dart';

/// Represents a single member subscription with an unpaid remaining balance.
class PendingBalanceEntry {
  const PendingBalanceEntry({
    required this.user,
    required this.subscriptionIndex,
    required this.subscription,
  });

  final UserModel user;
  final int subscriptionIndex;
  final SubscriptionModel subscription;
}

/// Actionable card for a member with a remaining balance.
class PendingMemberTile extends StatelessWidget {
  const PendingMemberTile({
    super.key,
    required this.entry,
    required this.amountsHidden,
  });

  final PendingBalanceEntry entry;
  final bool amountsHidden;

  Future<void> _recordPayment(BuildContext context) async {
    final cubit = context.read<UserCubit>();
    final ok = await showRecordPaymentDialog(
      context: context,
      subscription: entry.subscription,
      onSave: (amount, note) => cubit.recordPayment(
        userId: entry.user.id,
        subscriptionIndex: entry.subscriptionIndex,
        amount: amount,
        note: note,
      ),
    );
    if (ok == true && context.mounted) {
      showCustomSnackBar(
        context,
        context.l10n.paymentRecorded,
        status: SnackBarStatus.success,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final dueDate = entry.subscription.paymentDueDate;
    final remainingLabel = amountsHidden
        ? kMaskedAmount
        : PaymentStatusBadge.formatAmount(entry.subscription.remainingAmount);
    final radius = BorderRadius.circular(AppLayout.radiusLg);

    return Material(
      color: AppColors.surfaceVariant,
      shape: RoundedRectangleBorder(
        borderRadius: radius,
        side: const BorderSide(color: AppColors.neutralBorder),
      ),
      child: InkWell(
        borderRadius: radius,
        onTap: () => Navigator.of(
          context,
        ).pushNamed(ScreensName.userInfo, arguments: entry.user.id),
        child: Padding(
          padding: const EdgeInsetsDirectional.all(AppLayout.md),
          child: Row(
            spacing: AppLayout.md,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  spacing: AppLayout.xs,
                  children: [
                    Text(
                      entry.user.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.semiB16.withColor(AppColors.white),
                    ),
                    Wrap(
                      spacing: AppLayout.sm,
                      runSpacing: AppLayout.xs,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          l10n.remainingBalanceBadge(remainingLabel),
                          style: context.med12.withColor(
                            AppColors.statusOrange,
                          ),
                        ),
                        if (dueDate != null)
                          Text(
                            l10n.dueDateLabel(dueDate.toFullYearMonthDay),
                            style: context.reg12.withColor(
                              AppColors.primaryLighter,
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              OutlinedButton.icon(
                onPressed: () => _recordPayment(context),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.primary,
                  side: const BorderSide(color: AppColors.olive),
                  padding: const EdgeInsetsDirectional.symmetric(
                    horizontal: AppLayout.md,
                    vertical: AppLayout.sm,
                  ),
                ),
                icon: const Icon(Icons.payments_outlined, size: 16),
                label: Text(
                  l10n.recordPayment,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
