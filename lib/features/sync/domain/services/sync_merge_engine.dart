import 'package:weider/features/sync/domain/models/sync_merge_result.dart';
import 'package:weider/features/user/data/models/user_model/user_model.dart';

/// Pure two-way Last-Write-Wins merge engine for peer-to-peer member sync.
class SyncMergeEngine {
  const SyncMergeEngine._();

  /// Resolves the authoritative UTC comparison timestamp for [user].
  ///
  /// Order of precedence: `updatedAt` -> `deletedAt` (when deleted) ->
  /// `createdAt` -> `startDate`.
  static DateTime effectiveTimestampUtc(UserModel user) {
    final ts =
        user.updatedAt ??
        (user.isDeleted ? user.deletedAt : null) ??
        user.createdAt ??
        user.startDate;
    return ts.toUtc();
  }

  /// Merges [localUsers] and [remoteUsers] using UTC Last-Write-Wins semantics.
  ///
  /// If [existingLocalImageNames] is provided, [SyncMergeResult.missingImageNamesToRequest]
  /// includes any non-deleted incoming user's `imageName` that is absent from
  /// [existingLocalImageNames]. When omitted, it falls back to comparing against
  /// the local user's state (new, previously soft-deleted, or changed imageName).
  static SyncMergeResult merge({
    required Map<String, UserModel> localUsers,
    required Map<String, UserModel> remoteUsers,
    Set<String>? existingLocalImageNames,
  }) {
    final usersToSaveLocally = <UserModel>[];
    final usersToSendRemotely = <UserModel>[];
    final missingImageNamesToRequest = <String>{};

    var added = 0;
    var updated = 0;
    var deleted = 0;
    var unchanged = 0;

    final allIds = <String>{...localUsers.keys, ...remoteUsers.keys}.toList()
      ..sort();

    for (final id in allIds) {
      final local = localUsers[id];
      final remote = remoteUsers[id];

      if (local == null && remote != null) {
        usersToSaveLocally.add(remote);
        if (remote.isDeleted) {
          deleted++;
        } else {
          added++;
          _collectMissingImageIfNeeded(
            remote: remote,
            local: null,
            existingLocalImageNames: existingLocalImageNames,
            sink: missingImageNamesToRequest,
          );
        }
        continue;
      }

      if (local != null && remote == null) {
        usersToSendRemotely.add(local);
        unchanged++;
        continue;
      }

      if (local == null || remote == null) continue;

      final localTs = effectiveTimestampUtc(local);
      final remoteTs = effectiveTimestampUtc(remote);

      if (remoteTs.isAfter(localTs)) {
        usersToSaveLocally.add(remote);
        if (remote.isDeleted) {
          if (local.isDeleted) {
            unchanged++;
          } else {
            deleted++;
          }
        } else {
          updated++;
          _collectMissingImageIfNeeded(
            remote: remote,
            local: local,
            existingLocalImageNames: existingLocalImageNames,
            sink: missingImageNamesToRequest,
          );
        }
      } else if (localTs.isAfter(remoteTs)) {
        usersToSendRemotely.add(local);
        unchanged++;
      } else {
        unchanged++;
      }
    }

    return SyncMergeResult(
      usersToSaveLocally: List<UserModel>.unmodifiable(usersToSaveLocally),
      usersToSendRemotely: List<UserModel>.unmodifiable(usersToSendRemotely),
      missingImageNamesToRequest: Set<String>.unmodifiable(
        missingImageNamesToRequest,
      ),
      added: added,
      updated: updated,
      deleted: deleted,
      unchanged: unchanged,
    );
  }

  static void _collectMissingImageIfNeeded({
    required UserModel remote,
    required UserModel? local,
    required Set<String>? existingLocalImageNames,
    required Set<String> sink,
  }) {
    if (remote.isDeleted) return;
    final imageName = remote.imageName?.trim();
    if (imageName == null || imageName.isEmpty) return;

    if (existingLocalImageNames != null) {
      if (!existingLocalImageNames.contains(imageName)) {
        sink.add(imageName);
      }
      return;
    }

    if (local == null || local.isDeleted || local.imageName != imageName) {
      sink.add(imageName);
    }
  }
}
