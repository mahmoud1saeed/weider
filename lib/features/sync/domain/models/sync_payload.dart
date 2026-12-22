import 'dart:convert';

import 'package:equatable/equatable.dart';
import 'package:weider/features/sync/domain/models/sync_manifest.dart';
import 'package:weider/features/user/data/models/subscription_model/subscription_model.dart';
import 'package:weider/features/user/data/models/user_model/user_model.dart';

/// JSON-serializable envelope used to exchange member records between peers.
class SyncPayload extends Equatable {
  final SyncManifest manifest;
  final List<UserModel> users;

  const SyncPayload({required this.manifest, required this.users});

  factory SyncPayload.fromUsers({
    required String deviceId,
    String? deviceName,
    required Iterable<UserModel> users,
    DateTime? exportedAt,
    int schemaVersion = SyncManifest.currentSchemaVersion,
  }) {
    final userList = users
        .map(_normalizeUserTimestampsUtc)
        .toList(growable: false);
    return SyncPayload(
      manifest: SyncManifest.fromUsers(
        deviceId: deviceId,
        deviceName: deviceName,
        users: userList,
        exportedAt: exportedAt,
        schemaVersion: schemaVersion,
      ),
      users: userList,
    );
  }

  factory SyncPayload.fromJson(Map<String, dynamic> json) {
    final rawUsers = (json['users'] as List<dynamic>?) ?? const [];
    final parsedUsers = rawUsers
        .map(
          (item) => _normalizeUserTimestampsUtc(
            UserModel.fromJson(Map<String, dynamic>.from(item as Map)),
          ),
        )
        .toList(growable: false);

    final manifestJson = json['manifest'];
    final manifest = manifestJson is Map
        ? SyncManifest.fromJson(Map<String, dynamic>.from(manifestJson))
        : SyncManifest.fromUsers(deviceId: '', users: parsedUsers);

    return SyncPayload(manifest: manifest, users: parsedUsers);
  }

  factory SyncPayload.fromJsonString(String source) =>
      SyncPayload.fromJson(jsonDecode(source) as Map<String, dynamic>);

  Map<String, UserModel> get usersById => {
    for (final user in users) user.id: user,
  };

  Map<String, dynamic> toJson() => <String, dynamic>{
    'manifest': manifest.toJson(),
    'users': users.map((u) => _normalizeUserTimestampsUtc(u).toJson()).toList(),
  };

  String toJsonString() => jsonEncode(toJson());

  static UserModel _normalizeUserTimestampsUtc(UserModel user) {
    final normalizedSubscriptions = user.subscriptions
        ?.map(_normalizeSubscriptionTimestampsUtc)
        .toList(growable: false);

    return user.copyWith(
      subscriptions: normalizedSubscriptions,
      updatedAt: user.updatedAt?.toUtc(),
      createdAt: user.createdAt?.toUtc(),
      deletedAt: user.deletedAt?.toUtc(),
    );
  }

  static SubscriptionModel _normalizeSubscriptionTimestampsUtc(
    SubscriptionModel subscription,
  ) {
    final normalizedPayments = subscription.payments
        ?.map((entry) => entry.copyWith(paidAt: entry.paidAt.toUtc()))
        .toList(growable: false);

    return subscription.copyWith(
      payments: normalizedPayments,
      paymentDueDate: subscription.paymentDueDate?.toUtc(),
    );
  }

  @override
  List<Object?> get props => [manifest, users];
}
