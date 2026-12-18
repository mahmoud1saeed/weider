import 'dart:developer';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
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

  AndroidFlutterLocalNotificationsPlugin? get _androidPlugin => _plugin
      .resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin
      >();

  @pragma('vm:entry-point')
  static void onBackgroundNotificationTap(NotificationResponse response) {
    final payload = response.payload;
    if (payload == null || payload.isEmpty) return;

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

    final launchDetails = await _plugin.getNotificationAppLaunchDetails();
    final launchPayload = launchDetails?.notificationResponse?.payload;
    if ((launchDetails?.didNotificationLaunchApp ?? false) &&
        launchPayload != null &&
        launchPayload.isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        navigatorKey.currentState?.pushNamed(
          ScreensName.userInfo,
          arguments: launchPayload,
        );
      });
    }
  }

  @override
  Future<void> requestPermission() async {
    await _androidPlugin?.requestNotificationsPermission();
  }

  Future<void> _createChannel() async {
    const channel = AndroidNotificationChannel(
      _channelId,
      _channelName,
      description: "Subscription notifications",
      importance: Importance.high,
    );

    await _androidPlugin?.createNotificationChannel(channel);
  }

  void _onNotificationTap(NotificationResponse response) {
    final payload = response.payload;

    log("Notification payload: $payload");

    if (payload == null || payload.isEmpty) return;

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
        importance: Importance.max,
        priority: Priority.max,
        category: AndroidNotificationCategory.reminder,
      ),
    );
  }

  Future<AndroidScheduleMode> _resolveScheduleMode() async {
    try {
      final canExact = await _androidPlugin?.canScheduleExactNotifications();
      if (canExact == true) {
        return AndroidScheduleMode.exactAllowWhileIdle;
      }
    } on PlatformException catch (e) {
      log("Exact alarm permission check failed: ${e.message}");
    }
    return AndroidScheduleMode.inexactAllowWhileIdle;
  }

  @override
  Future<void> showNow({required NotificationRequest request}) async {
    try {
      await _plugin.show(
        request.id,
        request.title,
        request.body,
        _notificationDetails,
        payload: request.payload,
      );
    } on PlatformException catch (e) {
      log("Failed to show notification ${request.id}: ${e.message}");
    }
  }

  @override
  Future<void> schedule({required NotificationRequest request}) async {
    if (!request.repeatDaily &&
        !request.scheduleDate.isAfter(tz.TZDateTime.now(tz.local))) {
      return;
    }

    final mode = await _resolveScheduleMode();
    final matchComponents = request.repeatDaily
        ? DateTimeComponents.time
        : null;

    try {
      await _plugin.zonedSchedule(
        request.id,
        request.title,
        request.body,
        request.scheduleDate,
        _notificationDetails,
        payload: request.payload,
        androidScheduleMode: mode,
        matchDateTimeComponents: matchComponents,
      );
    } on PlatformException catch (e) {
      if (mode == AndroidScheduleMode.exactAllowWhileIdle) {
        try {
          await _plugin.zonedSchedule(
            request.id,
            request.title,
            request.body,
            request.scheduleDate,
            _notificationDetails,
            payload: request.payload,
            androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
            matchDateTimeComponents: matchComponents,
          );
          return;
        } on PlatformException catch (fallbackError) {
          log(
            "Fallback inexact schedule failed for ${request.id}: ${fallbackError.message}",
          );
        }
      } else {
        log("Failed to schedule notification ${request.id}: ${e.message}");
      }
    } on ArgumentError catch (e) {
      log("Invalid schedule arguments for ${request.id}: $e");
    }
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
