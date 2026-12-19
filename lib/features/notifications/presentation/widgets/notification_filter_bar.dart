import 'package:flutter/material.dart';
import 'package:weider/core/extension/localization_on_string.dart';
import 'package:weider/core/extension/text_style_on_context.dart';
import 'package:weider/core/extension/with_color_on_text_style.dart';
import 'package:weider/core/theme/app_colors.dart';
import 'package:weider/core/theme/app_layout.dart';
import 'package:weider/features/notifications/presentation/controllers/notification_center_state.dart';

class NotificationFilterBar extends StatelessWidget {
  const NotificationFilterBar({
    super.key,
    required this.selectedFilter,
    required this.unreadCount,
    required this.onFilterChanged,
  });

  final NotificationFilter selectedFilter;
  final int unreadCount;
  final ValueChanged<NotificationFilter> onFilterChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppLayout.lg,
        vertical: AppLayout.sm,
      ),
      child: Row(
        spacing: AppLayout.sm,
        children: [
          _Chip(
            label: l10n.all,
            selected: selectedFilter == NotificationFilter.all,
            onTap: () => onFilterChanged(NotificationFilter.all),
          ),
          _Chip(
            label: unreadCount > 0
                ? '${l10n.unread} ($unreadCount)'
                : l10n.unread,
            selected: selectedFilter == NotificationFilter.unread,
            onTap: () => onFilterChanged(NotificationFilter.unread),
          ),
        ],
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return FilterChip(
      label: Text(
        label,
        style: context.med14.withColor(
          selected ? AppColors.primaryDark : AppColors.lightGray,
        ),
      ),
      selected: selected,
      showCheckmark: false,
      backgroundColor: AppColors.surfaceVariant,
      selectedColor: AppColors.primary,
      side: BorderSide(
        color: selected ? AppColors.primary : AppColors.neutralBorder,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppLayout.radiusPill),
      ),
      onSelected: (_) => onTap(),
    );
  }
}

Future<bool> showClearNotificationsDialog(BuildContext context) async {
  final l10n = context.l10n;
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      backgroundColor: AppColors.surfaceLow,
      title: Text(
        l10n.clearNotificationsTitle,
        style: context.semiB18.withColor(AppColors.white),
      ),
      content: Text(
        l10n.clearNotificationsBody,
        style: context.med14.withColor(AppColors.primaryLighter),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(false),
          child: Text(
            l10n.cancel,
            style: context.med14.withColor(AppColors.primaryLighter),
          ),
        ),
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(true),
          child: Text(
            l10n.clearAll,
            style: context.semiB14.withColor(AppColors.errorLight),
          ),
        ),
      ],
    ),
  );
  return confirmed == true;
}
