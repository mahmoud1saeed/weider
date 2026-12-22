import 'package:flutter/material.dart';
import 'package:weider/core/extension/localization_on_string.dart';
import 'package:weider/features/user/presentation/widgets/renew_button.dart';

import '../../../../../core/extension/extension_on_date_time.dart';
import '../../../../../core/extension/text_style_on_context.dart';
import '../../../../../core/extension/with_color_on_text_style.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../data/models/user_model/user_model.dart';
import '../../view/user_info_screen.dart';
import '../add_edit_users_widgets/image_part/image_with_status.dart';

class MainSection extends StatelessWidget {
  const MainSection({super.key, required this.user});
  final UserModel user;
  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final expireDateCount = user.endDate.expireDay;
    return Container(
      padding: EdgeInsets.all(24),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        color: AppColors.surfaceLow,
      ),
      child: Column(
        spacing: 16,
        children: [
          ImageWithStatus(
            isActive: user.isActive,
            imageName: user.imageName,
            size: (size.width / 3),
          ),

          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                user.name,
                style: context.semiB20.withColor(AppColors.white),
              ),
              Text(
                "$expireDateCount ${context.l10n.daysLeft}",
                style: context.semiB16.withColor(
                  expireDateCount < 3
                      ? AppColors.errorLight
                      : AppColors.primaryLighter,
                ),
              ),
            ],
          ),

          SizedBox(
            width: size.width / 2,
            child: LinearProgressIndicator(
              color: AppColors.primary,
              backgroundColor: AppColors.surface,
              minHeight: 10,
              borderRadius: BorderRadius.circular(16),

              value:
                  ((user.endDate.expireDay) /
                  (user.startDate.totalDays(user.endDate))),
            ),
          ),
          if (user.endDate.expireDay <= 3)
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                EditUserInfoButton(userModel: user),
                Expanded(child: RenewButton(currentUser: user)),
              ],
            ),
        ],
      ),
    );
  }
}
