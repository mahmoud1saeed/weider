import 'package:weider/features/user/domain/services/notifications/notification_request.dart';

abstract interface class NotificationService {
  Future<void> init();

  Future<void> requestPermission();

  Future<void> showNow({required NotificationRequest request});

  Future<void> schedule({required NotificationRequest request});

  Future<void> cancel({required int notificationId});

  Future<void> cancelAll();
}
