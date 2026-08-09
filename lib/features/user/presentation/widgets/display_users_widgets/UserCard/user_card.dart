import 'package:flutter/material.dart';
import 'package:weider/core/extension/extension_on_date_time.dart';
import 'package:weider/core/extension/text_style_on_context.dart';
import 'package:weider/core/extension/with_color_on_text_style.dart';
import 'package:weider/core/routes.dart';
import 'package:weider/core/theme/app_colors.dart';
import 'package:weider/features/user/data/models/user_model/user_model.dart';
import 'package:weider/features/user/presentation/widgets/display_users_widgets/UserCard/day_remaining_container.dart';
import 'package:weider/features/user/presentation/widgets/display_users_widgets/UserCard/image_review.dart';
import 'package:weider/features/user/presentation/widgets/renew_button.dart';
import 'package:weider/features/user/presentation/widgets/user_info_widgets/contact_info.dart';

import '../../../../../../core/extension/localization_on_string.dart';

class UserCard extends StatelessWidget {
  const UserCard({super.key, required this.userModel});
  final UserModel userModel;

  Widget _imageAndRemainingDays(BuildContext context, int restDayes) {
    final remainingText = restDayes == 1
        ? '$restDayes ${context.l10n.day} ${context.l10n.remaining}'
        : '$restDayes ${context.l10n.days} ${context.l10n.remaining}';

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ImageReview(userModel: userModel),
        if (restDayes > 0)
          DayRemaingingContainer(title: remainingText, isSoon: restDayes < 5)
        else
          DayRemaingingContainer(title: context.l10n.expiredLabel, isSoon: true),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final restDays = userModel.endDate.expireDay;
    return Container(
      margin: EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: AppColors.surfaceVariant,
        borderRadius: BorderRadius.circular(16),
      ),
      padding: EdgeInsets.all(12),
      child: InkWell(
        onTap: () {
          Navigator.pushNamed(
            context,
            ScreensName.userInfo,
            arguments: userModel.id,
          );
        },
        child: SizedBox(
          // height: 28.5.sp(context),
          // height: 100,
          child: Row(
            spacing: 16,
            children: [
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,

                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 12,
                  children: [
                    _imageAndRemainingDays(context, restDays),
                    _UserNameAndPhone(
                      spacing: 12,
                      name: userModel.name,
                      phoneNumber: userModel.phone,
                    ),
                    // _lastRow(context),
                    _LastRow(user: userModel),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _UserNameAndPhone extends StatelessWidget {
  const _UserNameAndPhone({
    required this.name,
    this.phoneNumber,
    required this.spacing,
  });
  final String name;
  final String? phoneNumber;
  final double spacing;
  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: spacing,
      children: [Text(name, style: context.semiB20.withColor(AppColors.white))],
    );
  }
}

class _LastRow extends StatelessWidget {
  const _LastRow({required this.user});

  final UserModel user;

  @override
  Widget build(BuildContext context) {
    return Row(
      spacing: 12,
      children: [
        if (user.endDate.expireDay <= 3) RenewButton(currentUser: user),
        if (user.phone != null)
          Expanded(
            child: PhoneWithContacts(phoneNumber: user.phone!, name: user.name),
          ),
      ],
    );
  }
}
