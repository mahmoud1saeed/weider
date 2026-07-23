import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_svg/svg.dart';
import 'package:weider/core/extension/extension_on_date_time.dart';
import 'package:weider/core/extension/text_style_on_context.dart';
import 'package:weider/core/extension/with_color_on_text_style.dart';
import 'package:weider/core/theme/app_colors.dart';
import 'package:weider/core/utils/images/app_images.dart';
import 'package:weider/features/user/data/models/user_model/user_model.dart';

import '../../../../../core/extension/localization_on_string.dart';

class AttentionRequiredSection extends StatelessWidget {
  const AttentionRequiredSection({super.key, required this.activeUsers});
  final List<UserModel> activeUsers;
  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 16,
      children: [
        Text(
          context.l10n.attentionRequired,
          style: context.semiB20
              .withColor(AppColors.white)
              .copyWith(letterSpacing: 1),
        ),
        Column(
          spacing: 12,
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            _CustomContainer(
              mainColor: AppColors.errorLight,
              secondaryColor: AppColors.expireColor,
              fillColor: AppColors.expireColor.withValues(alpha: 0.2),
              icon: SvgPicture.asset(AppVectorImages.expireToday),
              value: activeUsers
                  .where((user) => user.endDate.expireDay == 0)
                  .length,
              expiredin: context.l10n.expiringToday,
            ),
            _CustomContainer(
              mainColor: AppColors.statusOrange,
              secondaryColor: AppColors.statusOrange.withValues(alpha: .2),
              fillColor: AppColors.surfaceVariant,
              icon: SvgPicture.asset(AppVectorImages.expire3),
              value: activeUsers
                  .where((user) => user.endDate.expireDay <= 3)
                  .length,
              expiredin: context.l10n.expiring3Days,
            ),
            _CustomContainer(
              mainColor: AppColors.statusBlue,
              secondaryColor: AppColors.statusBlue,
              fillColor: AppColors.surfaceVariant,
              icon: SvgPicture.asset(AppVectorImages.expire7),
              value: activeUsers
                  .where((user) => user.endDate.expireDay <= 7)
                  .length,
              expiredin: context.l10n.expiring7Days,
            ),
          ],
        ),
      ],
    );
  }
}

class _CustomContainer extends StatelessWidget {
  const _CustomContainer({
    required this.mainColor,
    required this.secondaryColor,
    required this.fillColor,
    required this.icon,
    required this.value,
    required this.expiredin,
  });
  final Color mainColor, secondaryColor, fillColor;
  final SvgPicture icon;
  final int value;
  final String expiredin;
  @override
  Widget build(BuildContext context) {
    return Container(
      alignment: AlignmentDirectional.centerStart,
      decoration: BoxDecoration(
        border: Border.all(color: mainColor, width: .25),
        borderRadius: BorderRadius.circular(12),
        color: fillColor,
      ),

      padding: EdgeInsets.all(16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.start,
        spacing: 12,
        children: [
          icon,
          Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                value.toString(),
                style: context.semiB20.withColor(mainColor),
              ),
              Text(
                expiredin,
                style: context.med12.withColor(AppColors.primaryLighter),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
