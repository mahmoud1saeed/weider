import 'package:weider/core/constants/typedefs/type_defs.dart';
import 'package:weider/features/notifications/data/models/notification_log_model.dart';

class NotificationLogLocalDataSource {
  const NotificationLogLocalDataSource({required NotificationLogBox box})
    : _box = box;

  final NotificationLogBox _box;

  Future<void> upsertLog(NotificationLogModel log) async {
    final existing = _box.get(log.id);
    final merged = existing == null
        ? log
        : log.copyWith(
            isRead: existing.isRead || log.isRead,
            isDismissed: existing.isDismissed || log.isDismissed,
          );
    await _box.put(merged.id, merged);
  }

  List<NotificationLogModel> getDeliveredLogs(DateTime nowUtc) {
    final cutoff = nowUtc.toUtc();
    final logs = _box.values
        .where(
          (log) => !log.isDismissed && !log.scheduledAt.toUtc().isAfter(cutoff),
        )
        .toList();
    logs.sort((a, b) => b.scheduledAt.compareTo(a.scheduledAt));
    return logs;
  }

  Future<void> markAsRead(String id) async {
    final existing = _box.get(id);
    if (existing == null || existing.isRead) return;
    await _box.put(id, existing.copyWith(isRead: true));
  }

  Future<void> markMatchingDeliveredAsRead({
    int? notificationId,
    String? userId,
    required DateTime nowUtc,
  }) async {
    final delivered = getDeliveredLogs(nowUtc);
    final updates = <String, NotificationLogModel>{};

    for (final log in delivered) {
      if (log.isRead) continue;
      final matchesNotificationId =
          notificationId != null && log.notificationId == notificationId;
      final matchesUserId =
          userId != null && userId.isNotEmpty && log.userId == userId;
      if (matchesNotificationId || matchesUserId) {
        updates[log.id] = log.copyWith(isRead: true);
      }
    }

    if (updates.isNotEmpty) {
      await _box.putAll(updates);
    }
  }

  Future<void> markAllAsRead(DateTime nowUtc) async {
    final delivered = getDeliveredLogs(nowUtc);
    final updates = <String, NotificationLogModel>{
      for (final log in delivered)
        if (!log.isRead) log.id: log.copyWith(isRead: true),
    };
    if (updates.isNotEmpty) {
      await _box.putAll(updates);
    }
  }

  Future<void> dismiss(String id) async {
    final existing = _box.get(id);
    if (existing == null || existing.isDismissed) return;
    await _box.put(id, existing.copyWith(isDismissed: true));
  }

  Future<void> clearAll(DateTime nowUtc) async {
    final delivered = getDeliveredLogs(nowUtc);
    final updates = <String, NotificationLogModel>{
      for (final log in delivered) log.id: log.copyWith(isDismissed: true),
    };
    if (updates.isNotEmpty) {
      await _box.putAll(updates);
    }
  }

  Future<void> deletePendingForUser(String userId, DateTime nowUtc) async {
    final cutoff = nowUtc.toUtc();
    final keysToDelete = _box.values
        .where(
          (log) =>
              log.userId == userId && log.scheduledAt.toUtc().isAfter(cutoff),
        )
        .map((log) => log.id)
        .toList();
    if (keysToDelete.isNotEmpty) {
      await _box.deleteAll(keysToDelete);
    }
  }

  Future<void> pruneOldLogs({int maxAgeDays = 60, DateTime? nowUtc}) async {
    final cutoff = (nowUtc ?? DateTime.now().toUtc()).toUtc().subtract(
      Duration(days: maxAgeDays),
    );
    final keysToDelete = _box.values
        .where((log) => log.scheduledAt.toUtc().isBefore(cutoff))
        .map((log) => log.id)
        .toList();
    if (keysToDelete.isNotEmpty) {
      await _box.deleteAll(keysToDelete);
    }
  }
}
