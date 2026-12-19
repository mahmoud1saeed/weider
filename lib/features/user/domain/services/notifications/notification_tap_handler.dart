import 'dart:async';
import 'dart:developer';

import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:weider/core/routes.dart';
import 'package:weider/features/notifications/data/data_sources/notification_log_local_data_source.dart';
import 'package:weider/main.dart';

void handleNotificationTapResponse(
  NotificationResponse response,
  NotificationLogLocalDataSource? logDataSource, {
  String logPrefix = 'Notification',
}) {
  final payload = response.payload;
  log('$logPrefix payload: $payload');
  if (logDataSource != null) {
    unawaited(
      logDataSource.markMatchingDeliveredAsRead(
        notificationId: response.id,
        userId: payload,
        nowUtc: DateTime.now().toUtc(),
      ),
    );
  }
  if (payload == null || payload.isEmpty) return;
  navigatorKey.currentState?.pushNamed(
    ScreensName.userInfo,
    arguments: payload,
  );
}
