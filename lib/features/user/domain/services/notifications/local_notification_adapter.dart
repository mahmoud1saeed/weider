import 'dart:developer';

import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:weider/features/user/domain/services/notifications/notification_request.dart';
import 'package:weider/features/user/domain/services/notifications/notification_service.dart';
import 'package:weider/main.dart';

import '../../../../../core/routes.dart';

class LocalNotificationAdapter implements NotificationService {
  LocalNotificationAdapter();

  
  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  static const String _channelId = "subscription";
  static const String _channelName = "Subscription";

  @pragma('vm:entry-point')
  static void onBackgroundNotificationTap(NotificationResponse response) {
    final payload = response.payload;
    if (payload == null) return;

    navigatorKey.currentState?.pushNamed(
      ScreensName.userInfo,
      arguments: payload,
    );
    log("Background payload: $payload");
  }

  @override
  Future<void> init() async {
    const android = AndroidInitializationSettings("@mipmap/launcher_icon");

    await _plugin.initialize(
      const InitializationSettings(android: android),
      onDidReceiveNotificationResponse: _onNotificationTap,
      onDidReceiveBackgroundNotificationResponse: onBackgroundNotificationTap,
    );

    await _createChannel();
  }

  @override
  Future<void> requestPermission() async {
    await _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.requestNotificationsPermission();
  }

  Future<void> _createChannel() async {
    const channel = AndroidNotificationChannel(
      _channelId,
      _channelName,
      description: "Subscription notifications",
      importance: Importance.high,
    );

    await _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.createNotificationChannel(channel);
  }

  void _onNotificationTap(NotificationResponse response) {
    final payload = response.payload;

    log("Notification payload: $payload");

    if (payload == null) return;

    navigatorKey.currentState?.pushNamed(
      ScreensName.userInfo,
      arguments: payload,
    );
  }

  NotificationDetails get _notificationDetails {
    return const NotificationDetails(
      android: AndroidNotificationDetails(
        _channelId,
        _channelName,
        importance: Importance.high,
        priority: Priority.high,
        category: AndroidNotificationCategory.reminder,
      ),
    );
  }

  @override
  Future<void> showNow({required NotificationRequest request}) async {
    await _plugin.show(
      request.id,
      request.title,
      request.body,
      _notificationDetails,
      payload: request.payload,
    );
  }

  @override
  Future<void> schedule({required NotificationRequest request}) async {
    await _plugin.zonedSchedule(
      request.id,
      request.title,
      request.body,
      request.scheduleDate,
      _notificationDetails,
      payload: request.payload,
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
    );
  }

  @override
  Future<void> cancel({required int notificationId}) async {
    await _plugin.cancel(notificationId);
  }

  @override
  Future<void> cancelAll() async {
    await _plugin.cancelAll();
  }

  Future<List<PendingNotificationRequest>> pendingNotifications() {
    return _plugin.pendingNotificationRequests();
  }
}
