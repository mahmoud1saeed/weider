import 'package:flutter/material.dart';
import 'package:weider/core/constants/intervals/intervals.dart';
import 'package:weider/core/extension/localization_on_string.dart';
import 'package:weider/core/extension/with_color_on_text_style.dart';
import 'package:weider/core/theme/app_colors.dart';

import '../../../../../core/extension/extension_on_date_time.dart';
import '../../../../../core/extension/text_style_on_context.dart';
import '../../../data/models/user_model/user_model.dart';
import '../../view/user_info_screen.dart';

class ActivePlan extends StatelessWidget {
  const ActivePlan({super.key, required this.user});
  final UserModel user;
  @override
  Widget build(BuildContext context) {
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
                Text(
                  "${user.startDate.toFullYearMonthDay}  ──  ${user.endDate.toFullYearMonthDay}",
                  style: context.reg16.withColor(AppColors.lightGray),
                ),
              ],
            ),
          ],
        ),
      ],
    );
  }
}
