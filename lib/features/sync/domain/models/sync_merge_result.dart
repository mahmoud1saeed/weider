import 'package:equatable/equatable.dart';
import 'package:weider/features/user/data/models/user_model/user_model.dart';

/// Output of a two-way Last-Write-Wins sync merge between local and remote data.
class SyncMergeResult extends Equatable {
  /// New or newer remote records to persist locally (including soft-deletes).
  final List<UserModel> usersToSaveLocally;

  /// Local records that are missing from or newer than remote.
  final List<UserModel> usersToSendRemotely;

  /// Unique image names needed for non-deleted incoming members.
  final Set<String> missingImageNamesToRequest;

  final int added;
  final int updated;
  final int deleted;
  final int unchanged;

  const SyncMergeResult({
    this.usersToSaveLocally = const [],
    this.usersToSendRemotely = const [],
    this.missingImageNamesToRequest = const {},
    this.added = 0,
    this.updated = 0,
    this.deleted = 0,
    this.unchanged = 0,
  });

  bool get hasLocalChanges => usersToSaveLocally.isNotEmpty;
  bool get hasRemoteChanges => usersToSendRemotely.isNotEmpty;

  @override
  List<Object?> get props => [
    usersToSaveLocally,
    usersToSendRemotely,
    missingImageNamesToRequest,
    added,
    updated,
    deleted,
    unchanged,
  ];
}
