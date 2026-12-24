import 'dart:convert';

import 'package:weider/features/cloud_backup/domain/entities/backup_exception.dart';
import 'package:weider/features/notifications/data/models/notification_log_model.dart';
import 'package:weider/features/user/data/models/user_model/user_model.dart';

class DecodedBackupPayload {
  const DecodedBackupPayload({
    required this.schemaVersion,
    required this.exportedAtUtc,
    required this.memberCount,
    required this.users,
    required this.notifications,
  });

  final int schemaVersion;
  final DateTime exportedAtUtc;
  final int memberCount;
  final Map<String, UserModel> users;
  final Map<String, NotificationLogModel> notifications;
}

class BackupJsonCodec {
  BackupJsonCodec._();

  static const int currentSchemaVersion = 1;
  static const String manifestFileName = 'backup.json';
  static const String usersBoxKey = 'users';
  static const String notificationsBoxKey = 'notifications_box';

  static String encode({
    required Map<dynamic, UserModel> users,
    required Map<dynamic, NotificationLogModel> notifications,
    required DateTime exportedAtUtc,
    required int memberCount,
  }) {
    final payload = <String, dynamic>{
      'schemaVersion': currentSchemaVersion,
      'exportedAtUtc': exportedAtUtc.toUtc().toIso8601String(),
      'memberCount': memberCount,
      'boxes': <String, dynamic>{
        usersBoxKey: <String, dynamic>{
          for (final entry in users.entries)
            entry.key.toString(): entry.value.toJson(),
        },
        notificationsBoxKey: <String, dynamic>{
          for (final entry in notifications.entries)
            entry.key.toString(): _notificationToJson(entry.value),
        },
      },
    };
    return jsonEncode(payload);
  }

  static DecodedBackupPayload decode(String rawJson) {
    final Object? decoded;
    try {
      decoded = jsonDecode(rawJson);
    } catch (e) {
      throw BackupException('ملف النسخة الاحتياطية تالف.', cause: e);
    }

    if (decoded is! Map<String, dynamic>) {
      throw const BackupException('تنسيق ملف النسخة الاحتياطية غير صالح.');
    }

    final version = decoded['schemaVersion'];
    if (version is! int) {
      throw const BackupException('إصدار النسخة الاحتياطية مفقود أو غير صالح.');
    }
    if (version != currentSchemaVersion) {
      throw BackupException(
        'إصدار النسخة الاحتياطية ($version) غير مدعوم في هذا الإصدار.',
      );
    }

    final boxes = decoded['boxes'];
    if (boxes is! Map<String, dynamic>) {
      throw const BackupException('بيانات الصناديق مفقودة داخل النسخة.');
    }

    final usersMap = _decodeUsers(boxes[usersBoxKey]);
    final notificationsMap = _decodeNotifications(boxes[notificationsBoxKey]);
    final exportedRaw = decoded['exportedAtUtc'];
    final exportedAtUtc = exportedRaw is String
        ? (DateTime.tryParse(exportedRaw)?.toUtc() ?? DateTime.now().toUtc())
        : DateTime.now().toUtc();
    final activeCount = usersMap.values.where((u) => !u.isDeleted).length;
    final storedCount = decoded['memberCount'];

    return DecodedBackupPayload(
      schemaVersion: version,
      exportedAtUtc: exportedAtUtc,
      memberCount: storedCount is int ? storedCount : activeCount,
      users: usersMap,
      notifications: notificationsMap,
    );
  }

  static Map<String, UserModel> _decodeUsers(Object? raw) {
    if (raw == null) return <String, UserModel>{};
    if (raw is! Map<String, dynamic>) {
      throw const BackupException('بيانات الأعضاء غير صالحة.');
    }
    try {
      return <String, UserModel>{
        for (final entry in raw.entries)
          entry.key: UserModel.fromJson(
            Map<String, dynamic>.from(entry.value as Map),
          ),
      };
    } catch (e) {
      throw BackupException('تعذّر قراءة بيانات الأعضاء من النسخة.', cause: e);
    }
  }

  static Map<String, NotificationLogModel> _decodeNotifications(Object? raw) {
    if (raw == null) return <String, NotificationLogModel>{};
    if (raw is! Map<String, dynamic>) {
      throw const BackupException('بيانات الإشعارات غير صالحة.');
    }
    try {
      return <String, NotificationLogModel>{
        for (final entry in raw.entries)
          entry.key: _notificationFromJson(
            Map<String, dynamic>.from(entry.value as Map),
          ),
      };
    } catch (e) {
      throw BackupException(
        'تعذّر قراءة بيانات الإشعارات من النسخة.',
        cause: e,
      );
    }
  }

  static Map<String, dynamic> _notificationToJson(NotificationLogModel log) {
    return <String, dynamic>{
      'id': log.id,
      'notificationId': log.notificationId,
      'title': log.title,
      'body': log.body,
      'scheduledAt': log.scheduledAt.toUtc().toIso8601String(),
      'userId': log.userId,
      'type': log.type,
      'isRead': log.isRead,
      'isDismissed': log.isDismissed,
    };
  }

  static NotificationLogModel _notificationFromJson(Map<String, dynamic> json) {
    return NotificationLogModel(
      id: json['id'] as String,
      notificationId: (json['notificationId'] as num).toInt(),
      title: json['title'] as String,
      body: json['body'] as String,
      scheduledAt: DateTime.parse(json['scheduledAt'] as String),
      userId: json['userId'] as String?,
      type: json['type'] as String,
      isRead: json['isRead'] as bool? ?? false,
      isDismissed: json['isDismissed'] as bool? ?? false,
    );
  }
}
