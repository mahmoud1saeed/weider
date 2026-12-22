import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:weider/core/extension/extension_on_date_time.dart';
import 'package:weider/core/extension/text_style_on_context.dart';
import 'package:weider/core/extension/with_color_on_text_style.dart';
import 'package:weider/core/theme/app_colors.dart';
import 'package:weider/core/theme/app_layout.dart';
import 'package:weider/core/utils/images/app_images.dart';
import 'package:weider/features/user/data/models/user_model/user_model.dart';

import '../../../../../core/extension/localization_on_string.dart';

class AttentionRequiredSection extends StatelessWidget {
  const AttentionRequiredSection({super.key, required this.activeUsers});
  final List<UserModel> activeUsers;
  @override
  Widget build(BuildContext context) {
    int expiringToday = 0;
    int expiring3Days = 0;
    int expiring7Days = 0;
    for (final user in activeUsers) {
      final days = user.endDate.expireDay;
      if (days == 0) {
        expiringToday++;
      }
      if (days <= 3) {
        expiring3Days++;
      }
      if (days <= 7) {
        expiring7Days++;
      }
    }

    final cards = [
      _CustomContainer(
        mainColor: AppColors.errorLight,
        fillColor: AppColors.expireColor.withValues(alpha: 0.2),
        icon: SvgPicture.asset(AppVectorImages.expireToday),
        value: expiringToday,
        expiredin: context.l10n.expiringToday,
      ),
      _CustomContainer(
        mainColor: AppColors.statusOrange,
        fillColor: AppColors.surfaceVariant,
        icon: SvgPicture.asset(AppVectorImages.expire3),
        value: expiring3Days,
        expiredin: context.l10n.expiring3Days,
      ),
      _CustomContainer(
        mainColor: AppColors.statusBlue,
        fillColor: AppColors.surfaceVariant,
        icon: SvgPicture.asset(AppVectorImages.expire7),
        value: expiring7Days,
        expiredin: context.l10n.expiring7Days,
      ),
    ];

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: AppLayout.lg,
      children: [
        Text(
          context.l10n.attentionRequired,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: context.semiB20
              .withColor(AppColors.white)
              .copyWith(letterSpacing: 1),
        ),
        LayoutBuilder(
          builder: (context, constraints) {
            if (AppLayout.isWidthExpanded(constraints.maxWidth)) {
              return Row(
                spacing: AppLayout.md,
                children: [for (final card in cards) Expanded(child: card)],
              );
            }
            return Column(
              spacing: AppLayout.md,
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: cards,
            );
          },
        ),
      ],
    );
  }
}

class _CustomContainer extends StatelessWidget {
  const _CustomContainer({
    required this.mainColor,
    required this.fillColor,
    required this.icon,
    required this.value,
    required this.expiredin,
  });
  final Color mainColor, fillColor;
  final SvgPicture icon;
  final int value;
  final String expiredin;
  @override
  Widget build(BuildContext context) {
    return Container(
      alignment: AlignmentDirectional.centerStart,
      decoration: BoxDecoration(
        border: Border.all(color: mainColor.withValues(alpha: 0.4), width: 0.6),
        borderRadius: BorderRadius.circular(AppLayout.radiusMd),
        color: fillColor,
      ),
      padding: const EdgeInsetsDirectional.all(AppLayout.lg),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.start,
        spacing: AppLayout.md,
        children: [
          Container(
            padding: const EdgeInsetsDirectional.all(AppLayout.sm),
            decoration: BoxDecoration(
              color: mainColor.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(AppLayout.radiusSm),
            ),
            child: icon,
          ),
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value.toString(),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.semiB20.withColor(mainColor),
                ),
                Text(
                  expiredin,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.med12.withColor(AppColors.primaryLighter),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
