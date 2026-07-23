import 'dart:developer';

import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:weider/features/user/data/models/user_model/user_model.dart';

import '../../../../core/services/notification_generator.dart';

class NotificationService {
  NotificationService();

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  static const String _channelId = "subscription";
  static const String _channelName = "Subscription";

  @pragma('vm:entry-point')
  static void onBackgroundNotificationTap(NotificationResponse response) {
    final payload = response.payload;

    log("Background payload: $payload");
  }

  Future<void> init() async {
    const android = AndroidInitializationSettings("@mipmap/launcher_icon");

    await _plugin.initialize(
      const InitializationSettings(android: android),
      onDidReceiveNotificationResponse: _onNotificationTap,
      onDidReceiveBackgroundNotificationResponse: onBackgroundNotificationTap,
    );

    await _createChannel();
  }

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

    // افتح صفحة العضو هنا
    // مثال:
    //
    // _navigatorKey.currentState?.pushNamed(
    //   ScreensName.userInfo,
    //   arguments: payload,
    // );
  }

  int _reminderId(String userId) => NotificationIdGenerator.reminderId(userId);

  int _expiredId(String userId) => NotificationIdGenerator.expiredId(userId);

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

  tz.TZDateTime _at9AM(DateTime date) {
    return tz.TZDateTime(tz.local, date.year, date.month, date.day, 9);
  }

  Future<void> showNow({
    required String userId,
    required String title,
    required String body,
  }) async {
    await _plugin.show(
      _expiredId(userId),
      title,
      body,
      _notificationDetails,
      payload: userId,
    );
  }

  Future<void> scheduleUserNotifications(
    UserModel user, {
    Duration reminderBefore = const Duration(days: 3),
    String? reminderTitle,
    String? reminderBody,
    String? expiredTitle,
    String? expiredBody,
  }) async {
    await cancelUserNotifications(user.id);

    final now = DateTime.now();

    if (!user.isActive) {
      await showNow(
        userId: user.id,
        title: expiredTitle ?? 'Subscription Expired',
        body: expiredBody ?? "${user.name}'s subscription has expired.",
      );
      return;
    }

    /// Reminder
    final reminderDate = user.endDate.subtract(reminderBefore);

    if (reminderDate.isAfter(now)) {
      await _plugin.zonedSchedule(
        _reminderId(user.id),
        reminderTitle ?? 'Subscription Reminder',
        reminderBody ?? "${user.name}'s subscription will expire in 3 days.",
        _at9AM(reminderDate),
        _notificationDetails,
        payload: user.id,
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      );
    }

    /// Expired
    final expiredDate = user.endDate.add(const Duration(days: 1));

    await _plugin.zonedSchedule(
      _expiredId(user.id),
      expiredTitle ?? 'Subscription Expired',
      expiredBody ?? "${user.name}'s subscription has expired.",
      _at9AM(expiredDate),
      _notificationDetails,
      payload: user.id,
      androidScheduleMode: AndroidScheduleMode.alarmClock,
    );
  }

  Future<void> cancelUserNotifications(String userId) async {
    await _plugin.cancel(_reminderId(userId));
    await _plugin.cancel(_expiredId(userId));
  }

  Future<void> cancelAll() async {
    await _plugin.cancelAll();
  }

  Future<List<PendingNotificationRequest>> pendingNotifications() {
    return _plugin.pendingNotificationRequests();
  }
}
