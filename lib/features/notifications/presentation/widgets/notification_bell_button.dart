import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:weider/core/extension/localization_on_string.dart';
import 'package:weider/core/routes.dart';
import 'package:weider/core/theme/app_colors.dart';
import 'package:weider/features/notifications/presentation/controllers/notification_center_cubit.dart';
import 'package:weider/features/notifications/presentation/controllers/notification_center_state.dart';

class NotificationBellButton extends StatelessWidget {
  const NotificationBellButton({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocSelector<NotificationCenterCubit, NotificationCenterState, int>(
      selector: (state) => state.unreadCount,
      builder: (context, unreadCount) {
        final label = unreadCount > 99 ? '99+' : '$unreadCount';
        return IconButton(
          tooltip: context.l10n.notifications,
          onPressed: () {
            context.read<NotificationCenterCubit>().loadNotifications();
            Navigator.of(context).pushNamed(ScreensName.notifications);
          },
          icon: Badge(
            isLabelVisible: unreadCount > 0,
            backgroundColor: AppColors.primary,
            textColor: AppColors.primaryDark,
            label: Text(
              label,
              style: const TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w700,
                color: AppColors.primaryDark,
              ),
            ),
            child: const Icon(
              Icons.notifications_outlined,
              color: AppColors.white,
            ),
          ),
        );
      },
    );
  }
}
