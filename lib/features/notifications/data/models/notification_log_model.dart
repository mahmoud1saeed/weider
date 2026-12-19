import 'package:equatable/equatable.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:weider/core/constants/adapter_keys.dart';

part 'notification_log_model.g.dart';

@HiveType(typeId: AdapterKeys.notificationLog)
class NotificationLogModel extends Equatable {
  static const String typePreExpiry = 'preExpiry';
  static const String typeExpiryDay = 'expiryDay';
  static const String typeDailySummary = 'dailySummary';

  @HiveField(0)
  final String id;

  @HiveField(1)
  final int notificationId;

  @HiveField(2)
  final String title;

  @HiveField(3)
  final String body;

  @HiveField(4)
  final DateTime scheduledAt;

  @HiveField(5)
  final String? userId;

  @HiveField(6)
  final String type;

  @HiveField(7)
  final bool isRead;

  @HiveField(8)
  final bool isDismissed;

  NotificationLogModel({
    required this.id,
    required this.notificationId,
    required this.title,
    required this.body,
    required DateTime scheduledAt,
    this.userId,
    required this.type,
    this.isRead = false,
    this.isDismissed = false,
  }) : scheduledAt = scheduledAt.toUtc();

  factory NotificationLogModel.forSchedule({
    required int notificationId,
    required String title,
    required String body,
    required DateTime scheduledAt,
    required String type,
    String? userId,
  }) {
    final utcDate = scheduledAt.toUtc();
    return NotificationLogModel(
      id: buildId(type: type, scheduledAt: utcDate, userId: userId),
      notificationId: notificationId,
      title: title,
      body: body,
      scheduledAt: utcDate,
      userId: userId,
      type: type,
    );
  }

  static String formatDateKey(DateTime date) {
    final utc = date.toUtc();
    final year = utc.year.toString().padLeft(4, '0');
    final month = utc.month.toString().padLeft(2, '0');
    final day = utc.day.toString().padLeft(2, '0');
    return '$year$month$day';
  }

  static String buildId({
    required String type,
    required DateTime scheduledAt,
    String? userId,
  }) {
    final dateKey = formatDateKey(scheduledAt);
    if (type == typeDailySummary || userId == null || userId.isEmpty) {
      return '${type}_$dateKey';
    }
    return '${userId}_${type}_$dateKey';
  }

  NotificationLogModel copyWith({
    String? id,
    int? notificationId,
    String? title,
    String? body,
    DateTime? scheduledAt,
    String? userId,
    String? type,
    bool? isRead,
    bool? isDismissed,
  }) {
    return NotificationLogModel(
      id: id ?? this.id,
      notificationId: notificationId ?? this.notificationId,
      title: title ?? this.title,
      body: body ?? this.body,
      scheduledAt: (scheduledAt ?? this.scheduledAt).toUtc(),
      userId: userId ?? this.userId,
      type: type ?? this.type,
      isRead: isRead ?? this.isRead,
      isDismissed: isDismissed ?? this.isDismissed,
    );
  }

  @override
  List<Object?> get props => [
    id,
    notificationId,
    title,
    body,
    scheduledAt.toUtc(),
    userId,
    type,
    isRead,
    isDismissed,
  ];
}
