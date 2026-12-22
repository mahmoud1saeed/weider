import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:weider/features/notifications/data/data_sources/notification_log_local_data_source.dart';
import 'package:weider/features/notifications/presentation/controllers/notification_center_state.dart';

typedef UtcNowProvider = DateTime Function();

class NotificationCenterCubit extends Cubit<NotificationCenterState> {
  NotificationCenterCubit({
    required NotificationLogLocalDataSource logDataSource,
    UtcNowProvider? nowProvider,
  }) : _logDataSource = logDataSource,
       _nowUtc = nowProvider ?? (() => DateTime.now().toUtc()),
       super(const NotificationCenterState());

  final NotificationLogLocalDataSource _logDataSource;
  final UtcNowProvider _nowUtc;

  int get unreadCount => state.unreadCount;

  void loadNotifications() {
    final delivered = _logDataSource.getDeliveredLogs(_nowUtc());
    emit(state.copyWith(logs: delivered, isLoading: false));
  }

  void setFilter(NotificationFilter filter) {
    if (state.filter == filter) return;
    emit(state.copyWith(filter: filter));
  }

  Future<void> markAsRead(String id) async {
    await _logDataSource.markAsRead(id);
    loadNotifications();
  }

  Future<void> markAllAsRead() async {
    await _logDataSource.markAllAsRead(_nowUtc());
    loadNotifications();
  }

  Future<void> dismissNotification(String id) async {
    await _logDataSource.dismiss(id);
    loadNotifications();
  }

  Future<void> clearAll() async {
    await _logDataSource.clearAll(_nowUtc());
    loadNotifications();
  }
}
