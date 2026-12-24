import 'package:flutter/material.dart';
import 'package:weider/core/extension/extension_on_date_time.dart';
import 'package:weider/core/extension/text_style_on_context.dart';
import 'package:weider/core/extension/with_color_on_text_style.dart';
import 'package:weider/core/routes.dart';
import 'package:weider/core/theme/app_colors.dart';
import 'package:weider/core/theme/app_layout.dart';
import 'package:weider/features/user/data/models/user_model/user_model.dart';
import 'package:weider/features/user/domain/services/payment_mode.dart';
import 'package:weider/features/user/presentation/widgets/display_users_widgets/UserCard/day_remaining_container.dart';
import 'package:weider/features/user/presentation/widgets/display_users_widgets/UserCard/image_review.dart';
import 'package:weider/features/user/presentation/widgets/payment/payment_status_badge.dart';
import 'package:weider/features/user/presentation/widgets/renew_button.dart';
import 'package:weider/features/user/presentation/widgets/user_info_widgets/contact_info.dart';

import '../../../../../../core/extension/localization_on_string.dart';

class UserCard extends StatelessWidget {
  const UserCard({
    super.key,
    required this.userModel,
    this.margin = const EdgeInsets.only(bottom: AppLayout.lg),
    this.isSelected = false,
    this.onTap,
  });
  final UserModel userModel;
  final EdgeInsetsGeometry margin;
  final bool isSelected;
  final VoidCallback? onTap;

  Widget _imageAndRemainingDays(BuildContext context, int restDayes) {
    final remainingText = restDayes == 1
        ? '$restDayes ${context.l10n.day} ${context.l10n.remaining}'
        : '$restDayes ${context.l10n.days} ${context.l10n.remaining}';

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: AppLayout.sm,
      children: [
        ImageReview(userModel: userModel),
        Flexible(
          child: restDayes > 0
              ? DayRemaingingContainer(
                  title: remainingText,
                  isSoon: restDayes < 5,
                )
              : DayRemaingingContainer(
                  title: context.l10n.expiredLabel,
                  isSoon: true,
                ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final restDays = userModel.endDate.expireDay;
    final radius = BorderRadius.circular(AppLayout.radiusLg);
    return Padding(
      padding: margin,
      child: Material(
        color: isSelected ? AppColors.oliveOpacity30 : AppColors.surfaceVariant,
        shape: RoundedRectangleBorder(
          borderRadius: radius,
          side: isSelected
              ? const BorderSide(color: AppColors.primary, width: 1.5)
              : BorderSide.none,
        ),
        child: InkWell(
          borderRadius: radius,
          onTap:
              onTap ??
              () {
                Navigator.pushNamed(
                  context,
                  ScreensName.userInfo,
                  arguments: userModel.id,
                );
              },
          child: Padding(
            padding: const EdgeInsetsDirectional.all(AppLayout.md),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: AppLayout.md,
              children: [
                _imageAndRemainingDays(context, restDays),
                Text(
                  userModel.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.semiB20.withColor(AppColors.white),
                ),
                PaymentStatusBadge(
                  remainingAmount: PaymentModeHelper.totalRemainingForUser(
                    userModel,
                  ),
                  advanceBalance: PaymentModeHelper.totalAdvanceForUser(
                    userModel,
                  ),
                ),
                _LastRow(user: userModel),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _LastRow extends StatelessWidget {
  const _LastRow({required this.user});

  final UserModel user;

  @override
  Widget build(BuildContext context) {
    return Row(
      spacing: AppLayout.md,
      children: [
        if (user.endDate.expireDay <= 3) RenewButton(currentUser: user),
        if (user.phone != null && user.phone!.isNotEmpty)
          Expanded(
            child: PhoneWithContacts(phoneNumber: user.phone!, name: user.name),
          ),
      ],
    );
  }
}
