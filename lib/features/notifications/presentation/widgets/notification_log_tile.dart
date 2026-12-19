import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:intl/intl.dart';
import 'package:weider/core/extension/localization_on_string.dart';
import 'package:weider/core/extension/text_style_on_context.dart';
import 'package:weider/core/extension/with_color_on_text_style.dart';
import 'package:weider/core/theme/app_colors.dart';
import 'package:weider/core/theme/app_layout.dart';
import 'package:weider/features/notifications/data/models/notification_log_model.dart';

class NotificationLogTile extends StatelessWidget {
  const NotificationLogTile({
    super.key,
    required this.log,
    required this.onTap,
    required this.onDismiss,
  });

  final NotificationLogModel log;
  final VoidCallback onTap;
  final VoidCallback onDismiss;

  ({IconData icon, Color accent, String label}) _metaForType(
    BuildContext context,
  ) {
    final l10n = context.l10n;
    return switch (log.type) {
      NotificationLogModel.typePreExpiry => (
        icon: Icons.schedule_rounded,
        accent: AppColors.statusOrange,
        label: l10n.notificationTypePreExpiry,
      ),
      NotificationLogModel.typeExpiryDay => (
        icon: Icons.warning_amber_rounded,
        accent: AppColors.errorLight,
        label: l10n.notificationTypeExpiryDay,
      ),
      _ => (
        icon: Icons.summarize_outlined,
        accent: AppColors.statusBlue,
        label: l10n.notificationTypeDailySummary,
      ),
    };
  }

  @override
  Widget build(BuildContext context) {
    final meta = _metaForType(context);
    final locale = Localizations.localeOf(context).toLanguageTag();
    final formattedDate = DateFormat.yMMMd(
      locale,
    ).add_jm().format(log.scheduledAt.toLocal());
    final isUnread = !log.isRead;

    return Dismissible(
      key: ValueKey(log.id),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: AlignmentDirectional.centerEnd,
        padding: const EdgeInsetsDirectional.only(end: AppLayout.lg),
        decoration: BoxDecoration(
          color: AppColors.expireColor,
          borderRadius: BorderRadius.circular(AppLayout.radiusMd),
        ),
        child: const Icon(Icons.delete_outline_rounded, color: AppColors.white),
      ),
      onDismissed: (_) => onDismiss(),
      child: Material(
        color: isUnread ? AppColors.surfaceVariant : AppColors.surfaceLow,
        borderRadius: BorderRadius.circular(AppLayout.radiusMd),
        child: InkWell(
          borderRadius: BorderRadius.circular(AppLayout.radiusMd),
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.all(AppLayout.md),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppLayout.radiusMd),
              border: Border.all(
                color: isUnread ? AppColors.olive : AppColors.neutralBorder,
              ),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: meta.accent.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(AppLayout.radiusSm),
                  ),
                  child: Icon(meta.icon, color: meta.accent, size: 22),
                ),
                const Gap(AppLayout.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              log.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style:
                                  (isUnread ? context.semiB14 : context.med14)
                                      .withColor(AppColors.white),
                            ),
                          ),
                          if (isUnread) ...[
                            const Gap(AppLayout.sm),
                            Container(
                              width: 8,
                              height: 8,
                              decoration: const BoxDecoration(
                                color: AppColors.primary,
                                shape: BoxShape.circle,
                              ),
                            ),
                          ],
                        ],
                      ),
                      const Gap(AppLayout.xs),
                      Text(
                        log.body,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: context.reg12.withColor(
                          AppColors.primaryLighter,
                        ),
                      ),
                      const Gap(AppLayout.sm),
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppLayout.sm,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: meta.accent.withValues(alpha: 0.14),
                              borderRadius: BorderRadius.circular(
                                AppLayout.radiusPill,
                              ),
                            ),
                            child: Text(
                              meta.label,
                              style: context.reg10.withColor(meta.accent),
                            ),
                          ),
                          const Gap(AppLayout.sm),
                          Expanded(
                            child: Text(
                              formattedDate,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              textAlign: TextAlign.end,
                              style: context.reg10.withColor(AppColors.gray),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
