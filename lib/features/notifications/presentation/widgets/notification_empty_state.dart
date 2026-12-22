import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:weider/core/extension/localization_on_string.dart';
import 'package:weider/core/extension/text_style_on_context.dart';
import 'package:weider/core/extension/with_color_on_text_style.dart';
import 'package:weider/core/theme/app_colors.dart';
import 'package:weider/core/theme/app_layout.dart';

class NotificationEmptyState extends StatelessWidget {
  const NotificationEmptyState({super.key, required this.isUnreadFilter});

  final bool isUnreadFilter;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppLayout.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                color: AppColors.surfaceVariant,
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.neutralBorder),
              ),
              child: Icon(
                isUnreadFilter
                    ? Icons.done_all_rounded
                    : Icons.notifications_none_rounded,
                size: 36,
                color: isUnreadFilter
                    ? AppColors.primary
                    : AppColors.primaryLighter,
              ),
            ),
            const Gap(AppLayout.lg),
            Text(
              isUnreadFilter
                  ? l10n.noUnreadNotifications
                  : l10n.noNotificationsYet,
              textAlign: TextAlign.center,
              style: context.semiB18.withColor(AppColors.white),
            ),
            const Gap(AppLayout.xs),
            Text(
              isUnreadFilter
                  ? l10n.noUnreadNotificationsHint
                  : l10n.noNotificationsHint,
              textAlign: TextAlign.center,
              style: context.med14.withColor(AppColors.primaryLighter),
            ),
          ],
        ),
      ),
    );
  }
}
