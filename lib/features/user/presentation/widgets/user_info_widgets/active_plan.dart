import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:weider/core/constants/intervals/intervals.dart';
import 'package:weider/core/extension/localization_on_string.dart';
import 'package:weider/core/extension/with_color_on_text_style.dart';
import 'package:weider/core/theme/app_colors.dart';
import 'package:weider/core/theme/app_layout.dart';
import 'package:weider/core/utils/custom_snack_bar.dart';
import 'package:weider/features/user/domain/services/payment_mode.dart';
import 'package:weider/features/user/presentation/controllers/user_cubit/user_cubit.dart';
import 'package:weider/features/user/presentation/widgets/payment/payment_entries_list.dart';
import 'package:weider/features/user/presentation/widgets/payment/payment_status_badge.dart';
import 'package:weider/features/user/presentation/widgets/payment/record_payment_dialog.dart';

import '../../../../../core/extension/extension_on_date_time.dart';
import '../../../../../core/extension/text_style_on_context.dart';
import '../../../data/models/user_model/user_model.dart';
import '../../view/user_info_screen.dart';

class ActivePlan extends StatelessWidget {
  const ActivePlan({super.key, required this.user});
  final UserModel user;

  @override
  Widget build(BuildContext context) {
    final activeIndex = PaymentModeHelper.activeSubscriptionIndex(user);
    final activeSub = activeIndex != null
        ? user.subscriptions![activeIndex]
        : null;
    final hasEntries =
        activeSub != null &&
        ((activeSub.payments?.isNotEmpty ?? false) ||
            activeSub.paymentDueDate != null);

    return CustomContainerData(
      title: context.l10n.activePlan,
      isSectionHeader: true,
      children: [
        Row(
          spacing: 16,
          children: [
            Expanded(
              child: CustomContainerData(
                title: context.l10n.planType,
                isSectionHeader: false,
                children: [
                  Text(
                    (user.intervalTime ?? Intervals.month).label(context.l10n),
                    style: context.semiB16.withColor(AppColors.white),
                  ),
                ],
              ),
            ),
            Expanded(
              child: CustomContainerData(
                title: context.l10n.price,
                isSectionHeader: false,
                children: [
                  Text(
                    user.price.toStringAsFixed(2),
                    style: context.semiB16.withColor(AppColors.primary),
                  ),
                ],
              ),
            ),
          ],
        ),
        CustomContainerData(
          title: context.l10n.duration,
          isSectionHeader: false,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Flexible(
                  child: Text(
                    "${user.startDate.toFullYearMonthDay}  ──  ${user.endDate.toFullYearMonthDay}",
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.reg16.withColor(AppColors.lightGray),
                  ),
                ),
              ],
            ),
          ],
        ),
        if (activeSub != null) ...[
          Wrap(
            spacing: AppLayout.sm,
            runSpacing: AppLayout.sm,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              PaymentStatusBadge(
                remainingAmount: activeSub.remainingAmount,
                advanceBalance: activeSub.advanceBalance,
              ),
              OutlinedButton.icon(
                onPressed: () async {
                  final cubit = context.read<UserCubit>();
                  final ok = await showRecordPaymentDialog(
                    context: context,
                    subscription: activeSub,
                    onSave: (amount, note) => cubit.recordPayment(
                      userId: user.id,
                      subscriptionIndex: activeIndex!,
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
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.primary,
                  side: const BorderSide(color: AppColors.olive),
                ),
                icon: const Icon(Icons.payments_outlined, size: 18),
                label: Text(context.l10n.recordPayment),
              ),
            ],
          ),
          if (hasEntries)
            PaymentEntriesList(
              entries: activeSub.payments ?? const [],
              paymentDueDate: activeSub.paymentDueDate,
            ),
        ],
      ],
    );
  }
}
