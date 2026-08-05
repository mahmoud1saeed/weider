import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:weider/core/constants/intervals/intervals.dart';
import 'package:weider/core/extension/localization_on_string.dart';
import 'package:weider/core/theme/app_colors.dart';
import 'package:weider/features/user/data/models/user_model/user_model.dart';
import 'package:weider/features/user/presentation/controllers/user_cubit/user_cubit.dart';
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
  Intervals selectedPlan = Intervals.month;
  DateTime selectedStartDateTime = DateTime.now();
  @override
  Widget build(BuildContext context) {
    return Dialog(
      elevation: 0,
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.all(20),
      child: Container(
        constraints: const BoxConstraints(maxWidth: 420),
        decoration: BoxDecoration(
          color: AppColors.surfaceLow,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: AppColors.white, width: .1),
          boxShadow: [
            BoxShadow(
              color: Colors.black..withValues(alpha: .5),
              blurRadius: 30,
              spreadRadius: 5,
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const DialogHeader(),

            Padding(
              padding: const EdgeInsets.all(24),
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

                  const SizedBox(height: 24),

                  SectionTitle(title: context.l10n.subscriptionInterval),

                  const SizedBox(height: 12),

                  SubscriptionSelector(
                    selectedPlan: selectedPlan,
                    onChanged: (intervalMonths) {
                      setState(() {
                        selectedPlan = intervalMonths;
                      });
                    },
                  ),

                  const SizedBox(height: 24),

                  ExpiryCard(
                    startDate: selectedStartDateTime,
                    intervals: selectedPlan,
                  ),

                  const SizedBox(height: 32),

                  ConfirmButton(
                    onTap: () {
                      context.read<UserCubit>().renew(
                        userId: widget.currentUser.id,
                        interval: selectedPlan,
                        renewDate: selectedStartDateTime,
                      );
                      Navigator.pop(context);
                    },
                  ),

                  const SizedBox(height: 12),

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
    );
  }
}
