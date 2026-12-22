import 'package:weider/features/notifications/data/data_sources/notification_log_local_data_source.dart';
import 'package:weider/features/notifications/data/models/notification_log_model.dart';
import 'package:weider/features/user/domain/services/notifications/notification_request.dart';
import 'package:weider/features/user/domain/services/notifications/notification_service.dart';

Future<void> scheduleAndLogNotification({
  required NotificationService service,
  required NotificationLogLocalDataSource? logDataSource,
  required NotificationRequest request,
  required String type,
  String? userId,
}) async {
  await service.schedule(request: request);
  await upsertNotificationLog(
    logDataSource: logDataSource,
    request: request,
    type: type,
    scheduledAt: request.scheduleDate,
    userId: userId,
  );
}

Future<void> upsertNotificationLog({
  required NotificationLogLocalDataSource? logDataSource,
  required NotificationRequest request,
  required String type,
  required DateTime scheduledAt,
  String? userId,
}) async {
  if (logDataSource == null) return;
  await logDataSource.upsertLog(
    NotificationLogModel.forSchedule(
      notificationId: request.id,
      title: request.title,
      body: request.body,
      scheduledAt: scheduledAt.toUtc(),
      type: type,
      userId: userId,
    ),
  );
}
