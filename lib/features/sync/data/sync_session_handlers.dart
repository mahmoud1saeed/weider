import 'package:weider/features/sync/data/sync_file_transfer_handler.dart';
import 'package:weider/features/sync/data/sync_protocol_messages.dart';
import 'package:weider/features/sync/data/sync_session_state.dart';
import 'package:weider/features/sync/domain/models/sync_manifest.dart';
import 'package:weider/features/sync/domain/repositories/nearby_transport.dart';
import 'package:weider/features/sync/domain/services/sync_merge_engine.dart';
import 'package:weider/features/user/data/data_sources/user_local_data_source.dart';

/// Handles manifest exchange, record merging, and image transfer protocol steps.
class SyncSessionHandlers {
  final NearbyTransport _transport;
  final UserLocalDataSource _userLocalDataSource;
  final String Function() _deviceIdProvider;
  final SyncFileTransferHandler _fileHandler;

  const SyncSessionHandlers({
    required NearbyTransport transport,
    required UserLocalDataSource userLocalDataSource,
    required String Function() deviceIdProvider,
    required SyncFileTransferHandler fileHandler,
  }) : _transport = transport,
       _userLocalDataSource = userLocalDataSource,
       _deviceIdProvider = deviceIdProvider,
       _fileHandler = fileHandler;

  Future<void> sendJson(String endpointId, Map<String, dynamic> payload) {
    return _transport.sendBytes(
      endpointId: endpointId,
      bytes: SyncProtocolMessages.encodeControlJson(payload),
    );
  }

  Future<void> sendLocalManifest(
    SyncSessionState session,
    String deviceName,
  ) async {
    final localUsers =
        (await _userLocalDataSource.getAllUsersIncludingDeleted()).match(
          (err) => throw err,
          (users) => users,
        );
    final payload = SyncPayload.fromUsers(
      deviceId: _deviceIdProvider(),
      deviceName: deviceName,
      users: localUsers,
    );
    final file = await _fileHandler.writeManifestTempFile(
      session.tempDir,
      payload.toJsonString(),
    );
    final payloadId = await _transport.sendFile(
      endpointId: session.endpointId,
      filePath: file.path,
    );
    await sendJson(
      session.endpointId,
      SyncProtocolMessages.manifestMeta(payloadId),
    );
  }

  Future<void> handleRemoteManifestFile(
    SyncSessionState session,
    String filePath,
  ) async {
    session.onProgress?.call(
      const SyncProgress(step: SyncCoordinatorStep.mergingRecords),
    );
    final remotePayload = SyncPayload.fromJsonString(
      await _fileHandler.readTextFile(filePath),
    );
    final localUsersList =
        (await _userLocalDataSource.getAllUsersIncludingDeleted()).match(
          (err) => throw err,
          (users) => users,
        );
    final existingLocalImages = <String>{};
    for (final user in remotePayload.users) {
      if (user.isDeleted) continue;
      final imageName = user.imageName?.trim();
      if (imageName != null &&
          imageName.isNotEmpty &&
          await _fileHandler.imageExists(imageName)) {
        existingLocalImages.add(imageName);
      }
    }
    final mergeResult = SyncMergeEngine.merge(
      localUsers: {for (final u in localUsersList) u.id: u},
      remoteUsers: remotePayload.usersById,
      existingLocalImageNames: existingLocalImages,
    );
    if (mergeResult.usersToSaveLocally.isNotEmpty) {
      (await _userLocalDataSource.storeUsers(
        users: mergeResult.usersToSaveLocally,
        preserveUpdatedAt: true,
      )).match((err) => throw err, (_) {});
    }
    session
      ..added = mergeResult.added
      ..updated = mergeResult.updated
      ..deleted = mergeResult.deleted
      ..unchanged = mergeResult.unchanged
      ..manifestMerged = true;
    final missingImages = <String>[
      for (final name in mergeResult.missingImageNamesToRequest)
        if (!(await _fileHandler.imageExists(name))) name,
    ];
    session.requestedImagesCount = missingImages.length;
    session.onProgress?.call(
      SyncProgress(
        step: SyncCoordinatorStep.transferringImages,
        imagesExpected: missingImages.length,
      ),
    );
    await sendJson(
      session.endpointId,
      SyncProtocolMessages.imageRequest(missingImages),
    );
    await _fileHandler.tryDeleteFile(filePath);
  }

  Future<void> handleImageRequest(
    SyncSessionState session,
    List<String> requestedNames,
  ) async {
    final sentNames = <String>[];
    for (final rawName in requestedNames) {
      final imageFile = await _fileHandler.resolveExistingImage(rawName);
      if (imageFile == null) continue;
      final payloadId = await _transport.sendFile(
        endpointId: session.endpointId,
        filePath: imageFile.path,
      );
      await sendJson(
        session.endpointId,
        SyncProtocolMessages.imageMeta(
          payloadId: payloadId,
          imageName: rawName,
        ),
      );
      sentNames.add(rawName);
    }
    await sendJson(
      session.endpointId,
      SyncProtocolMessages.imagesDone(sentNames),
    );
    session.sentAllRequestedImages = true;
  }

  Future<void> handleRemoteImageFile(
    SyncSessionState session,
    String imageName,
    String filePath,
  ) async {
    final safeName = _fileHandler.validateSafeName(imageName);
    if (safeName != null) {
      await _fileHandler.saveReceivedImage(filePath, safeName);
      session.receivedImageNames.add(safeName);
      session.imagesSynced++;
      session.onProgress?.call(
        SyncProgress(
          step: SyncCoordinatorStep.transferringImages,
          imagesReceived: session.imagesSynced,
          imagesExpected: session.expectedImageTotal,
        ),
      );
    }
    await _fileHandler.tryDeleteFile(filePath);
  }
}
