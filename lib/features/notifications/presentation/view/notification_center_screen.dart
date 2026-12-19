import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';
import 'package:weider/core/extension/localization_on_string.dart';
import 'package:weider/core/extension/text_style_on_context.dart';
import 'package:weider/core/extension/with_color_on_text_style.dart';
import 'package:weider/core/routes.dart';
import 'package:weider/core/theme/app_colors.dart';
import 'package:weider/core/theme/app_layout.dart';
import 'package:weider/core/utils/custom_snack_bar.dart';
import 'package:weider/features/notifications/data/models/notification_log_model.dart';
import 'package:weider/features/notifications/presentation/controllers/notification_center_cubit.dart';
import 'package:weider/features/notifications/presentation/controllers/notification_center_state.dart';
import 'package:weider/features/notifications/presentation/widgets/notification_empty_state.dart';
import 'package:weider/features/notifications/presentation/widgets/notification_filter_bar.dart';
import 'package:weider/features/notifications/presentation/widgets/notification_log_tile.dart';
import 'package:weider/features/user/presentation/controllers/user_cubit/user_cubit.dart';
import 'package:weider/features/user/presentation/widgets/reminder_settings_sheet.dart';

class NotificationCenterScreen extends StatefulWidget {
  const NotificationCenterScreen({super.key});

  @override
  State<NotificationCenterScreen> createState() =>
      _NotificationCenterScreenState();
}

class _NotificationCenterScreenState extends State<NotificationCenterScreen> {
  @override
  void initState() {
    super.initState();
    context.read<NotificationCenterCubit>().loadNotifications();
  }

  Future<void> _onTapLog(NotificationLogModel log) async {
    await context.read<NotificationCenterCubit>().markAsRead(log.id);
    if (!mounted) return;
    final userId = log.userId;
    if (userId == null || userId.isEmpty) return;

    final user = context.read<UserCubit>().state.users[userId];
    if (user == null) {
      showCustomSnackBar(
        context,
        context.l10n.memberNotFound,
        status: SnackBarStatus.info,
      );
      return;
    }
    Navigator.of(context).pushNamed(ScreensName.userInfo, arguments: userId);
  }

  Future<void> _confirmClearAll() async {
    final confirmed = await showClearNotificationsDialog(context);
    if (confirmed && mounted) {
      await context.read<NotificationCenterCubit>().clearAll();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return BlocBuilder<NotificationCenterCubit, NotificationCenterState>(
      builder: (context, state) {
        final cubit = context.read<NotificationCenterCubit>();
        final items = state.filteredLogs;
        return Scaffold(
          appBar: AppBar(
            title: Text(
              l10n.notifications,
              style: context.semiB18.withColor(AppColors.white),
            ),
            actions: [
              IconButton(
                tooltip: l10n.reminderSettings,
                onPressed: () => showReminderSettingsSheet(context),
                icon: const Icon(Icons.settings_outlined),
              ),
              IconButton(
                tooltip: l10n.markAllRead,
                onPressed: state.unreadCount > 0 ? cubit.markAllAsRead : null,
                icon: const Icon(Icons.done_all_rounded),
              ),
              IconButton(
                tooltip: l10n.clearAll,
                onPressed: state.logs.isNotEmpty ? _confirmClearAll : null,
                icon: const Icon(Icons.delete_sweep_outlined),
              ),
            ],
          ),
          body: SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: AppLayout.maxContentWidth,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    NotificationFilterBar(
                      selectedFilter: state.filter,
                      unreadCount: state.unreadCount,
                      onFilterChanged: cubit.setFilter,
                    ),
                    Expanded(
                      child: items.isEmpty
                          ? NotificationEmptyState(
                              isUnreadFilter:
                                  state.filter == NotificationFilter.unread,
                            )
                          : RefreshIndicator(
                              onRefresh: () async => cubit.loadNotifications(),
                              child: ListView.separated(
                                physics: const AlwaysScrollableScrollPhysics(),
                                padding: const EdgeInsets.all(AppLayout.lg),
                                itemCount: items.length,
                                separatorBuilder: (_, _) =>
                                    const Gap(AppLayout.sm),
                                itemBuilder: (context, index) {
                                  final log = items[index];
                                  return NotificationLogTile(
                                    log: log,
                                    onTap: () => _onTapLog(log),
                                    onDismiss: () {
                                      cubit.dismissNotification(log.id);
                                      showCustomSnackBar(
                                        context,
                                        l10n.notificationDismissed,
                                        status: SnackBarStatus.info,
                                      );
                                    },
                                  );
                                },
                              ),
                            ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
