import 'package:flutter_test/flutter_test.dart';
import 'package:weider/core/constants/intervals/intervals.dart';
import 'package:weider/features/sync/domain/models/sync_manifest.dart';
import 'package:weider/features/sync/domain/services/sync_merge_engine.dart';
import 'package:weider/features/user/data/models/subscription_model/subscription_model.dart';
import 'package:weider/features/user/data/models/user_model/user_model.dart';

UserModel _makeUser({
  required String id,
  String name = 'Member',
  DateTime? startDate,
  DateTime? createdAt,
  DateTime? updatedAt,
  String? imageName,
  bool isDeleted = false,
  DateTime? deletedAt,
  List<SubscriptionModel> subscriptions = const [],
  int version = 0,
}) {
  return UserModel(
    id: id,
    name: name,
    startDate: startDate ?? DateTime.utc(2026, 1, 1),
    phone: '01000000000',
    intervalTime: Intervals.month,
    price: 300,
    imageName: imageName,
    createdAt: createdAt,
    updatedAt: updatedAt,
    isDeleted: isDeleted,
    deletedAt: deletedAt,
    subscriptions: subscriptions,
    version: version,
  );
}

void main() {
  group('SyncManifest & SyncPayload JSON serialization', () {
    test(
      'round-trips users, subscriptions, soft-delete, imageName and UTC ISO-8601 timestamps',
      () {
        final localUpdatedAt = DateTime(2026, 6, 10, 14, 30, 15);
        final deletedAt = DateTime.utc(2026, 6, 11, 8, 0, 0);

        final activeUser = _makeUser(
          id: 'u-1',
          name: 'Ahmed',
          imageName: 'ahmed.jpg',
          createdAt: DateTime.utc(2026, 5, 1, 9, 0),
          updatedAt: localUpdatedAt,
          subscriptions: [
            SubscriptionModel(
              startDate: DateTime.utc(2026, 4, 1),
              intervalMonths: Intervals.threeMonth,
              price: 800,
            ),
          ],
          version: 2,
        );
        final deletedUser = _makeUser(
          id: 'u-2',
          name: 'Removed',
          imageName: 'removed.jpg',
          createdAt: DateTime.utc(2026, 5, 1, 9, 0),
          updatedAt: deletedAt,
          isDeleted: true,
          deletedAt: deletedAt,
        );

        final payload = SyncPayload.fromUsers(
          deviceId: 'device-A',
          deviceName: 'Coach Phone',
          users: [activeUser, deletedUser],
          exportedAt: DateTime(2026, 6, 12, 10, 0),
        );

        final jsonMap = payload.toJson();
        final usersJson = jsonMap['users'] as List<dynamic>;
        final firstUserJson = usersJson.first as Map<String, dynamic>;
        expect((firstUserJson['updatedAt'] as String).endsWith('Z'), isTrue);
        expect((firstUserJson['createdAt'] as String).endsWith('Z'), isTrue);
        expect(
          (jsonMap['manifest'] as Map<String, dynamic>)['exportedAt'],
          endsWith('Z'),
        );

        final decoded = SyncPayload.fromJsonString(payload.toJsonString());
        expect(decoded.manifest.deviceId, 'device-A');
        expect(decoded.manifest.deviceName, 'Coach Phone');
        expect(decoded.manifest.userCount, 2);
        expect(decoded.manifest.activeUserCount, 1);
        expect(decoded.manifest.deletedUserCount, 1);
        expect(decoded.manifest.imageNames, ['ahmed.jpg']);
        expect(decoded.manifest.exportedAt.isUtc, isTrue);

        final byId = decoded.usersById;
        expect(byId['u-1']!.name, 'Ahmed');
        expect(byId['u-1']!.imageName, 'ahmed.jpg');
        expect(byId['u-1']!.updatedAt!.isUtc, isTrue);
        expect(
          byId['u-1']!.updatedAt!.isAtSameMomentAs(localUpdatedAt.toUtc()),
          isTrue,
        );
        expect(byId['u-1']!.subscriptions?.length, 1);
        expect(
          byId['u-1']!.subscriptions!.first.intervalMonths,
          Intervals.threeMonth,
        );
        expect(byId['u-1']!.isDeleted, isFalse);
        expect(byId['u-1']!.deletedAt, isNull);

        expect(byId['u-2']!.isDeleted, isTrue);
        expect(byId['u-2']!.deletedAt, deletedAt);
        expect(byId['u-2']!.updatedAt, deletedAt);
      },
    );
  });

  group('SyncMergeEngine.merge', () {
    test('saves new remote user locally and requests its image', () {
      final remoteUser = _makeUser(
        id: 'r-1',
        name: 'New Remote',
        imageName: 'r1.jpg',
        updatedAt: DateTime.utc(2026, 6, 1, 10),
      );

      final result = SyncMergeEngine.merge(
        localUsers: const {},
        remoteUsers: {'r-1': remoteUser},
      );

      expect(result.usersToSaveLocally, [remoteUser]);
      expect(result.usersToSendRemotely, isEmpty);
      expect(result.missingImageNamesToRequest, {'r1.jpg'});
      expect(result.added, 1);
      expect(result.updated, 0);
      expect(result.deleted, 0);
      expect(result.unchanged, 0);
    });

    test('queues local-only user to send remotely without local changes', () {
      final localUser = _makeUser(
        id: 'l-1',
        name: 'Local Only',
        imageName: 'l1.jpg',
        updatedAt: DateTime.utc(2026, 6, 1, 10),
      );

      final result = SyncMergeEngine.merge(
        localUsers: {'l-1': localUser},
        remoteUsers: const {},
      );

      expect(result.usersToSaveLocally, isEmpty);
      expect(result.usersToSendRemotely, [localUser]);
      expect(result.missingImageNamesToRequest, isEmpty);
      expect(result.added, 0);
      expect(result.updated, 0);
      expect(result.deleted, 0);
      expect(result.unchanged, 1);
    });

    test('newer local wins over older remote', () {
      final localUser = _makeUser(
        id: 'u-1',
        name: 'Local Newer',
        imageName: 'same.jpg',
        updatedAt: DateTime.utc(2026, 6, 2, 12),
        version: 2,
      );
      final remoteUser = _makeUser(
        id: 'u-1',
        name: 'Remote Older',
        imageName: 'same.jpg',
        updatedAt: DateTime.utc(2026, 6, 2, 11),
        version: 1,
      );

      final result = SyncMergeEngine.merge(
        localUsers: {'u-1': localUser},
        remoteUsers: {'u-1': remoteUser},
      );

      expect(result.usersToSaveLocally, isEmpty);
      expect(result.usersToSendRemotely, [localUser]);
      expect(result.missingImageNamesToRequest, isEmpty);
      expect(result.unchanged, 1);
      expect(result.updated, 0);
    });

    test('newer remote wins over older local', () {
      final localUser = _makeUser(
        id: 'u-1',
        name: 'Local Older',
        imageName: 'old.jpg',
        updatedAt: DateTime.utc(2026, 6, 2, 11),
      );
      final remoteUser = _makeUser(
        id: 'u-1',
        name: 'Remote Newer',
        imageName: 'new.jpg',
        updatedAt: DateTime.utc(2026, 6, 2, 12),
      );

      final result = SyncMergeEngine.merge(
        localUsers: {'u-1': localUser},
        remoteUsers: {'u-1': remoteUser},
      );

      expect(result.usersToSaveLocally, [remoteUser]);
      expect(result.usersToSendRemotely, isEmpty);
      expect(result.missingImageNamesToRequest, {'new.jpg'});
      expect(result.updated, 1);
      expect(result.unchanged, 0);
    });

    test('remote soft-delete propagates locally without requesting image', () {
      final localUser = _makeUser(
        id: 'u-del',
        name: 'Active Locally',
        imageName: 'avatar.jpg',
        updatedAt: DateTime.utc(2026, 6, 2, 10),
      );
      final remoteDeleted = _makeUser(
        id: 'u-del',
        name: 'Active Locally',
        imageName: 'avatar.jpg',
        isDeleted: true,
        deletedAt: DateTime.utc(2026, 6, 2, 11),
        updatedAt: DateTime.utc(2026, 6, 2, 11),
      );

      final result = SyncMergeEngine.merge(
        localUsers: {'u-del': localUser},
        remoteUsers: {'u-del': remoteDeleted},
      );

      expect(result.usersToSaveLocally, [remoteDeleted]);
      expect(result.usersToSendRemotely, isEmpty);
      expect(result.missingImageNamesToRequest, isEmpty);
      expect(result.deleted, 1);
      expect(result.updated, 0);
    });

    test('newer local edit revives and wins over older remote soft-delete', () {
      final localRevived = _makeUser(
        id: 'u-revive',
        name: 'Edited After Delete',
        imageName: 'revived.jpg',
        isDeleted: false,
        updatedAt: DateTime.utc(2026, 6, 2, 15),
        version: 3,
      );
      final remoteDeleted = _makeUser(
        id: 'u-revive',
        name: 'Deleted Earlier',
        imageName: 'revived.jpg',
        isDeleted: true,
        deletedAt: DateTime.utc(2026, 6, 2, 12),
        updatedAt: DateTime.utc(2026, 6, 2, 12),
        version: 2,
      );

      final result = SyncMergeEngine.merge(
        localUsers: {'u-revive': localRevived},
        remoteUsers: {'u-revive': remoteDeleted},
      );

      expect(result.usersToSaveLocally, isEmpty);
      expect(result.usersToSendRemotely, [localRevived]);
      expect(result.missingImageNamesToRequest, isEmpty);
      expect(result.deleted, 0);
      expect(result.unchanged, 1);
    });

    test(
      'newer remote edit revives older local soft-delete and requests image',
      () {
        final localDeleted = _makeUser(
          id: 'u-revive-local',
          name: 'Deleted Earlier',
          imageName: 'same.jpg',
          isDeleted: true,
          deletedAt: DateTime.utc(2026, 6, 2, 10),
          updatedAt: DateTime.utc(2026, 6, 2, 10),
        );
        final remoteRevived = _makeUser(
          id: 'u-revive-local',
          name: 'Revived Remotely',
          imageName: 'same.jpg',
          isDeleted: false,
          updatedAt: DateTime.utc(2026, 6, 2, 14),
        );

        final result = SyncMergeEngine.merge(
          localUsers: {'u-revive-local': localDeleted},
          remoteUsers: {'u-revive-local': remoteRevived},
        );

        expect(result.usersToSaveLocally, [remoteRevived]);
        expect(result.usersToSendRemotely, isEmpty);
        expect(result.missingImageNamesToRequest, {'same.jpg'});
        expect(result.updated, 1);
      },
    );

    test(
      'equal UTC timestamps are idempotent across timezone representations',
      () {
        final tsUtc = DateTime.utc(2026, 6, 5, 9, 30, 0);
        final tsLocal = tsUtc.toLocal();

        final localUser = _makeUser(
          id: 'u-eq',
          name: 'Same',
          imageName: 'same.jpg',
          updatedAt: tsLocal,
        );
        final remoteUser = _makeUser(
          id: 'u-eq',
          name: 'Same',
          imageName: 'same.jpg',
          updatedAt: tsUtc,
        );

        final result = SyncMergeEngine.merge(
          localUsers: {'u-eq': localUser},
          remoteUsers: {'u-eq': remoteUser},
        );

        expect(result.usersToSaveLocally, isEmpty);
        expect(result.usersToSendRemotely, isEmpty);
        expect(result.missingImageNamesToRequest, isEmpty);
        expect(result.unchanged, 1);
        expect(result.hasLocalChanges, isFalse);
        expect(result.hasRemoteChanges, isFalse);
      },
    );

    test('falls back from updatedAt to createdAt then startDate', () {
      final localWithCreatedOnly = _makeUser(
        id: 'u-fallback-1',
        createdAt: DateTime.utc(2026, 6, 3, 10),
        startDate: DateTime.utc(2026, 1, 1),
      );
      final remoteWithStartOnly = _makeUser(
        id: 'u-fallback-1',
        startDate: DateTime.utc(2026, 6, 4, 10),
      );

      final result = SyncMergeEngine.merge(
        localUsers: {'u-fallback-1': localWithCreatedOnly},
        remoteUsers: {'u-fallback-1': remoteWithStartOnly},
      );

      expect(result.usersToSaveLocally, [remoteWithStartOnly]);
      expect(result.updated, 1);
    });

    test(
      'detects missing images accurately with and without existingLocalImageNames',
      () {
        final localSameImg = _makeUser(
          id: 'u-same-img',
          imageName: 'shared.jpg',
          updatedAt: DateTime.utc(2026, 6, 1, 10),
        );
        final remoteSameImgNewer = _makeUser(
          id: 'u-same-img',
          imageName: 'shared.jpg',
          updatedAt: DateTime.utc(2026, 6, 1, 12),
        );
        final remoteNew1 = _makeUser(
          id: 'u-new-1',
          imageName: 'missing_1.jpg',
          updatedAt: DateTime.utc(2026, 6, 1, 12),
        );
        final remoteNew2Dup = _makeUser(
          id: 'u-new-2',
          imageName: 'missing_1.jpg',
          updatedAt: DateTime.utc(2026, 6, 1, 12),
        );
        final remoteEmptyImg = _makeUser(
          id: 'u-empty-img',
          imageName: '   ',
          updatedAt: DateTime.utc(2026, 6, 1, 12),
        );
        final remoteDeleted = _makeUser(
          id: 'u-del-only',
          imageName: 'deleted_img.jpg',
          isDeleted: true,
          deletedAt: DateTime.utc(2026, 6, 1, 12),
          updatedAt: DateTime.utc(2026, 6, 1, 12),
        );

        final withoutSet = SyncMergeEngine.merge(
          localUsers: {'u-same-img': localSameImg},
          remoteUsers: {
            'u-same-img': remoteSameImgNewer,
            'u-new-1': remoteNew1,
            'u-new-2': remoteNew2Dup,
            'u-empty-img': remoteEmptyImg,
            'u-del-only': remoteDeleted,
          },
        );

        expect(withoutSet.missingImageNamesToRequest, {'missing_1.jpg'});
        expect(withoutSet.added, 3);
        expect(withoutSet.updated, 1);
        expect(withoutSet.deleted, 1);

        // When existingLocalImageNames reports 'shared.jpg' is actually missing on disk
        final withSet = SyncMergeEngine.merge(
          localUsers: {'u-same-img': localSameImg},
          remoteUsers: {
            'u-same-img': remoteSameImgNewer,
            'u-new-1': remoteNew1,
          },
          existingLocalImageNames: const {'missing_1.jpg'},
        );

        expect(withSet.missingImageNamesToRequest, {'shared.jpg'});
      },
    );
  });
}
