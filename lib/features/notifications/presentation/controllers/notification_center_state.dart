import 'package:equatable/equatable.dart';
import 'package:weider/features/notifications/data/models/notification_log_model.dart';

enum NotificationFilter { all, unread }

class NotificationCenterState extends Equatable {
  const NotificationCenterState({
    this.logs = const [],
    this.filter = NotificationFilter.all,
    this.isLoading = false,
  });

  final List<NotificationLogModel> logs;
  final NotificationFilter filter;
  final bool isLoading;

  int get unreadCount => logs.where((log) => !log.isRead).length;

  List<NotificationLogModel> get filteredLogs {
    if (filter == NotificationFilter.unread) {
      return logs.where((log) => !log.isRead).toList();
    }
    return logs;
  }

  NotificationCenterState copyWith({
    List<NotificationLogModel>? logs,
    NotificationFilter? filter,
    bool? isLoading,
  }) {
    return NotificationCenterState(
      logs: logs ?? this.logs,
      filter: filter ?? this.filter,
      isLoading: isLoading ?? this.isLoading,
    );
  }

  @override
  List<Object?> get props => [logs, filter, isLoading];
}
