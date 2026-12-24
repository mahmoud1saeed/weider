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

import '../../../../../../core/extension/localization_on_string.dart';

class UserCard extends StatelessWidget {
  const UserCard({
    super.key,
    required this.userModel,
    this.margin = const EdgeInsets.only(bottom: AppLayout.sm),
    this.isSelected = false,
    this.onTap,
  });
  final UserModel userModel;
  final EdgeInsetsGeometry margin;
  final bool isSelected;
  final VoidCallback? onTap;

  static const double _avatarSize = 54.0;

  @override
  Widget build(BuildContext context) {
    final restDays = userModel.endDate.expireDay;
    final remainingText = restDays == 1
        ? '$restDays ${context.l10n.day} ${context.l10n.remaining}'
        : '$restDays ${context.l10n.days} ${context.l10n.remaining}';
    final remainingAmount = PaymentModeHelper.totalRemainingForUser(userModel);
    final advanceBalance = PaymentModeHelper.totalAdvanceForUser(userModel);
    final hasPaymentBadge = remainingAmount > 0 || advanceBalance > 0;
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
            padding: const EdgeInsetsDirectional.symmetric(
              horizontal: AppLayout.md,
              vertical: AppLayout.md,
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              spacing: AppLayout.md,
              children: [
                ImageReview(
                  userModel: userModel,
                  size: _avatarSize,
                  borderRadius: AppLayout.radiusMd,
                ),
                Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 6,
                    children: [
                      Text(
                        userModel.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.semiB16.withColor(AppColors.white),
                      ),
                      Wrap(
                        spacing: AppLayout.xs,
                        runSpacing: AppLayout.xs,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          DayRemaingingContainer(
                            title: restDays > 0
                                ? remainingText
                                : context.l10n.expiredLabel,
                            isSoon: restDays < 5,
                            compact: true,
                          ),
                          if (hasPaymentBadge)
                            PaymentStatusBadge(
                              remainingAmount: remainingAmount,
                              advanceBalance: advanceBalance,
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
                if (restDays <= 3)
                  RenewButton(currentUser: userModel, compact: true),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
