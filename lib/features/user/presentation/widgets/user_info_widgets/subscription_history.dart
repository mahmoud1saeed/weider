import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:weider/core/extension/localization_on_string.dart';
import 'package:weider/core/extension/text_style_on_context.dart';
import 'package:weider/core/extension/with_color_on_text_style.dart';
import 'package:weider/core/theme/app_layout.dart';
import 'package:weider/core/utils/custom_snack_bar.dart';
import 'package:weider/features/user/data/models/subscription_model/subscription_model.dart';
import 'package:weider/features/user/presentation/controllers/user_cubit/user_cubit.dart';
import 'package:weider/features/user/presentation/view/user_info_screen.dart';
import 'package:weider/features/user/presentation/widgets/payment/payment_entries_list.dart';
import 'package:weider/features/user/presentation/widgets/payment/payment_status_badge.dart';
import 'package:weider/features/user/presentation/widgets/payment/record_payment_dialog.dart';

import '../../../../../core/extension/extension_on_date_time.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../data/models/user_model/user_model.dart';

class SubscriptionHistory extends StatelessWidget {
  const SubscriptionHistory({super.key, required this.user});
  final UserModel user;
  @override
  Widget build(BuildContext context) {
    final subscriptions = user.subscriptions ?? const <SubscriptionModel>[];
    return CustomContainerData(
      title: context.l10n.subscriptionHistory,
      isSectionHeader: true,
      children: List.generate(
        subscriptions.length,
        (index) => SubscriptionCard(
          userId: user.id,
          subscriptionIndex: index,
          subscription: subscriptions[index],
        ),
      ),
    );
  }
}

class SubscriptionCard extends StatelessWidget {
  const SubscriptionCard({
    super.key,
    required this.userId,
    required this.subscriptionIndex,
    required this.subscription,
  });

  final String userId;
  final int subscriptionIndex;
  final SubscriptionModel subscription;

  @override
  Widget build(BuildContext context) {
    final entries = subscription.payments ?? const [];
    final hasDetails =
        entries.isNotEmpty || subscription.paymentDueDate != null;

    return Container(
      decoration: BoxDecoration(
        color: AppColors.surfaceBright,
        borderRadius: BorderRadius.circular(AppLayout.radiusMd),
      ),
      padding: const EdgeInsetsDirectional.all(AppLayout.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: AppLayout.sm,
        children: [
          Row(
            spacing: AppLayout.md,
            children: [
              const Icon(
                Icons.subscriptions_outlined,
                color: AppColors.primary,
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      subscription.intervalMonths.intervalName,
                      style: context.semiB16.withColor(AppColors.lightGray),
                    ),
                    Text(
                      "${subscription.startDate.toFullYearMonthDay} ── ${subscription.endDate.toFullYearMonthDay}",
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.med14.withColor(AppColors.lightGray),
                    ),
                  ],
                ),
              ),
              Text(
                subscription.price.toStringAsFixed(2),
                style: context.semiB16.withColor(AppColors.primary),
              ),
            ],
          ),
          if (subscription.remainingAmount > 0 ||
              subscription.advanceBalance > 0)
            Wrap(
              spacing: AppLayout.sm,
              runSpacing: AppLayout.xs,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                PaymentStatusBadge(
                  remainingAmount: subscription.remainingAmount,
                  advanceBalance: subscription.advanceBalance,
                ),
                if (subscription.remainingAmount > 0)
                  TextButton.icon(
                    onPressed: () async {
                      final cubit = context.read<UserCubit>();
                      final ok = await showRecordPaymentDialog(
                        context: context,
                        subscription: subscription,
                        onSave: (amount, note) => cubit.recordPayment(
                          userId: userId,
                          subscriptionIndex: subscriptionIndex,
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
                    },
                    icon: const Icon(Icons.payments_outlined, size: 16),
                    label: Text(context.l10n.recordPayment),
                  ),
              ],
            ),
          if (hasDetails)
            PaymentEntriesList(
              entries: entries,
              paymentDueDate: subscription.paymentDueDate,
            ),
        ],
      ),
    );
  }
}
