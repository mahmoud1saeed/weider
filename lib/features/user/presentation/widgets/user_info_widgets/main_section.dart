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

  static const double _wideBreakpoint = 400;
  static const double _widePhotoSize = 116;
  static const double _mobilePhotoSize = 120;

  @override
  Widget build(BuildContext context) {
    final expireDateCount = user.endDate.expireDay;
    final totalDays = user.startDate.totalDays(user.endDate);
    final progress = totalDays <= 0
        ? 0.0
        : (expireDateCount / totalDays).clamp(0.0, 1.0);
    final daysColor = expireDateCount < 3
        ? AppColors.errorLight
        : AppColors.primaryLighter;
    final showActions = expireDateCount <= 3;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        color: AppColors.surfaceLow,
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final isWide = constraints.maxWidth >= _wideBreakpoint;
          final actions = showActions
              ? Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  spacing: 8,
                  children: [
                    EditUserInfoButton(userModel: user),
                    Expanded(child: RenewButton(currentUser: user)),
                  ],
                )
              : null;

          final progressBar = LinearProgressIndicator(
            color: AppColors.primary,
            backgroundColor: AppColors.surface,
            minHeight: 8,
            borderRadius: BorderRadius.circular(16),
            value: progress,
          );

          if (isWide) {
            return Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              spacing: 16,
              children: [
                ImageWithStatus(
                  isActive: user.isActive,
                  imageName: user.imageName,
                  size: _widePhotoSize,
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    spacing: 8,
                    children: [
                      Text(
                        user.name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: context.semiB20.withColor(AppColors.white),
                      ),
                      Text(
                        "$expireDateCount ${context.l10n.daysLeft}",
                        style: context.semiB16.withColor(daysColor),
                      ),
                      progressBar,
                      if (actions != null) ...[
                        const SizedBox(height: 4),
                        actions,
                      ],
                    ],
                  ),
                ),
              ],
            );
          }

          return Column(
            mainAxisSize: MainAxisSize.min,
            spacing: 12,
            children: [
              ImageWithStatus(
                isActive: user.isActive,
                imageName: user.imageName,
                size: _mobilePhotoSize,
              ),
              Column(
                mainAxisSize: MainAxisSize.min,
                spacing: 4,
                children: [
                  Text(
                    user.name,
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: context.semiB20.withColor(AppColors.white),
                  ),
                  Text(
                    "$expireDateCount ${context.l10n.daysLeft}",
                    style: context.semiB16.withColor(daysColor),
                  ),
                ],
              ),
              FractionallySizedBox(widthFactor: 0.75, child: progressBar),
              if (actions != null) actions,
            ],
          );
        },
      ),
    );
  }
}
