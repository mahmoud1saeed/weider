import 'package:timezone/timezone.dart';

class NotificationRequest {
  final int id;
  final String title;
  final String body;
  final String? payload;
  final TZDateTime scheduleDate;

  const NotificationRequest({
    required this.id,
    required this.title,
    required this.body,
    this.payload,
    required this.scheduleDate,
  });
}
