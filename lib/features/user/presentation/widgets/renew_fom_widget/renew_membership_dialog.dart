import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:weider/core/constants/intervals/intervals.dart';
import 'package:weider/core/extension/localization_on_string.dart';
import 'package:weider/core/theme/app_colors.dart';
import 'package:weider/core/theme/app_layout.dart';
import 'package:weider/features/user/data/models/user_model/user_model.dart';
import 'package:weider/features/user/domain/services/payment_mode.dart';
import 'package:weider/features/user/presentation/controllers/user_cubit/user_cubit.dart';
import 'package:weider/features/user/presentation/widgets/payment/payment_mode_selector.dart';
import 'package:weider/features/user/presentation/widgets/renew_fom_widget/confirm_button.dart';
import 'package:weider/features/user/presentation/widgets/renew_fom_widget/date_field.dart';
import 'package:weider/features/user/presentation/widgets/renew_fom_widget/expiry_card.dart'
    show ExpiryCard;
import 'package:weider/features/user/presentation/widgets/renew_fom_widget/member_card.dart';

import 'dialog_header.dart';
import 'section_title.dart';
import 'supscription_selector.dart';

class RenewMembershipDialog extends StatefulWidget {
  const RenewMembershipDialog({super.key, required this.currentUser});
  final UserModel currentUser;
  @override
  State<RenewMembershipDialog> createState() => _RenewMembershipDialogState();
}

class _RenewMembershipDialogState extends State<RenewMembershipDialog> {
  final _formKey = GlobalKey<FormState>();
  Intervals selectedPlan = Intervals.month;
  DateTime selectedStartDateTime = DateTime.now();
  PaymentMode paymentMode = PaymentMode.full;
  double? initialAmountPaid;
  DateTime? paymentDueDate;
  @override
  Widget build(BuildContext context) {
    return Dialog(
      elevation: 0,
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(
        horizontal: AppLayout.lg,
        vertical: AppLayout.xl,
      ),
      child: SafeArea(
        child: Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.viewInsetsOf(context).bottom,
          ),
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: AppLayout.maxContentWidth,
            ),
            child: Container(
              decoration: BoxDecoration(
                color: AppColors.surfaceLow,
                borderRadius: BorderRadius.circular(AppLayout.radiusPill),
                border: Border.all(color: AppColors.white, width: .1),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: .5),
                    blurRadius: 30,
                    spreadRadius: 5,
                  ),
                ],
              ),
              child: SingleChildScrollView(
                child: Form(
                  key: _formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const DialogHeader(),
                      Padding(
                        padding: const EdgeInsetsDirectional.all(AppLayout.xl),
                        child: Column(
                          children: [
                            MemberCard(user: widget.currentUser),
                            const SizedBox(height: 28),
                            SectionTitle(title: context.l10n.startDate),
                            const SizedBox(height: 10),
                            DateField(
                              initDateTime: selectedStartDateTime,
                              selectedDate: (selectedDate) {
                                setState(() {
                                  selectedStartDateTime = selectedDate;
                                });
                              },
                            ),
                            const SizedBox(height: AppLayout.xl),
                            SectionTitle(
                              title: context.l10n.subscriptionInterval,
                            ),
                            const SizedBox(height: AppLayout.md),
                            SubscriptionSelector(
                              selectedPlan: selectedPlan,
                              onChanged: (intervalMonths) {
                                setState(() {
                                  selectedPlan = intervalMonths;
                                });
                              },
                            ),
                            const SizedBox(height: AppLayout.xl),
                            PaymentModeSelector(
                              mode: paymentMode,
                              initialAmountPaid: initialAmountPaid,
                              paymentDueDate: paymentDueDate,
                              onModeChanged: (mode) {
                                setState(() {
                                  paymentMode = mode;
                                  if (mode != PaymentMode.partial) {
                                    initialAmountPaid = null;
                                  }
                                  if (mode == PaymentMode.full) {
                                    paymentDueDate = null;
                                  }
                                });
                              },
                              onAmountPaidChanged: (amount) {
                                initialAmountPaid = amount;
                              },
                              onDueDateChanged: (date) {
                                setState(() => paymentDueDate = date);
                              },
                            ),
                            const SizedBox(height: AppLayout.xl),
                            ExpiryCard(
                              startDate: selectedStartDateTime,
                              intervals: selectedPlan,
                            ),
                            const SizedBox(height: AppLayout.xxl),
                            ConfirmButton(
                              onTap: () {
                                if (!(_formKey.currentState?.validate() ??
                                    false)) {
                                  return;
                                }
                                context.read<UserCubit>().renew(
                                  userId: widget.currentUser.id,
                                  interval: selectedPlan,
                                  renewDate: selectedStartDateTime,
                                  paymentMode: paymentMode,
                                  initialAmountPaid: initialAmountPaid,
                                  paymentDueDate: paymentDueDate,
                                );
                                Navigator.pop(context);
                              },
                            ),
                            const SizedBox(height: AppLayout.md),
                            TextButton(
                              onPressed: () {
                                Navigator.pop(context);
                              },
                              child: Text(context.l10n.cancelAndReturn),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
