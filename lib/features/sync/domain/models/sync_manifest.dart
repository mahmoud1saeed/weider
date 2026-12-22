import 'dart:convert';

import 'package:equatable/equatable.dart';
import 'package:weider/features/user/data/models/user_model/user_model.dart';

export 'sync_payload.dart';

/// Lightweight metadata header describing a peer's sync snapshot.
class SyncManifest extends Equatable {
  static const int currentSchemaVersion = 1;

  final int schemaVersion;
  final String deviceId;
  final String? deviceName;
  final DateTime exportedAt;
  final int userCount;
  final int activeUserCount;
  final int deletedUserCount;
  final List<String> imageNames;

  const SyncManifest({
    this.schemaVersion = currentSchemaVersion,
    required this.deviceId,
    this.deviceName,
    required this.exportedAt,
    required this.userCount,
    required this.activeUserCount,
    required this.deletedUserCount,
    this.imageNames = const [],
  });

  factory SyncManifest.fromUsers({
    required String deviceId,
    String? deviceName,
    required Iterable<UserModel> users,
    DateTime? exportedAt,
    int schemaVersion = currentSchemaVersion,
  }) {
    final userList = users.toList(growable: false);
    var activeCount = 0;
    var deletedCount = 0;
    final images = <String>{};

    for (final user in userList) {
      if (user.isDeleted) {
        deletedCount++;
      } else {
        activeCount++;
        final imageName = user.imageName?.trim();
        if (imageName != null && imageName.isNotEmpty) {
          images.add(imageName);
        }
      }
    }

    return SyncManifest(
      schemaVersion: schemaVersion,
      deviceId: deviceId,
      deviceName: deviceName,
      exportedAt: (exportedAt ?? DateTime.now()).toUtc(),
      userCount: userList.length,
      activeUserCount: activeCount,
      deletedUserCount: deletedCount,
      imageNames: images.toList()..sort(),
    );
  }

  factory SyncManifest.fromJson(Map<String, dynamic> json) {
    return SyncManifest(
      schemaVersion: (json['schemaVersion'] as num?)?.toInt() ?? 1,
      deviceId: json['deviceId'] as String? ?? '',
      deviceName: json['deviceName'] as String?,
      exportedAt: json['exportedAt'] == null
          ? DateTime.fromMillisecondsSinceEpoch(0, isUtc: true)
          : DateTime.parse(json['exportedAt'] as String).toUtc(),
      userCount: (json['userCount'] as num?)?.toInt() ?? 0,
      activeUserCount: (json['activeUserCount'] as num?)?.toInt() ?? 0,
      deletedUserCount: (json['deletedUserCount'] as num?)?.toInt() ?? 0,
      imageNames:
          (json['imageNames'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .where((e) => e.isNotEmpty)
              .toList() ??
          const [],
    );
  }

  factory SyncManifest.fromJsonString(String source) =>
      SyncManifest.fromJson(jsonDecode(source) as Map<String, dynamic>);

  Map<String, dynamic> toJson() => <String, dynamic>{
    'schemaVersion': schemaVersion,
    'deviceId': deviceId,
    'deviceName': deviceName,
    'exportedAt': exportedAt.toUtc().toIso8601String(),
    'userCount': userCount,
    'activeUserCount': activeUserCount,
    'deletedUserCount': deletedUserCount,
    'imageNames': imageNames,
  };

  String toJsonString() => jsonEncode(toJson());

  @override
  List<Object?> get props => [
    schemaVersion,
    deviceId,
    deviceName,
    exportedAt.toUtc(),
    userCount,
    activeUserCount,
    deletedUserCount,
    imageNames,
  ];
}
