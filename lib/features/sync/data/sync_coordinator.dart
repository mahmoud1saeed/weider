import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:equatable/equatable.dart';
import 'package:path/path.dart' as p;
import 'package:uuid/uuid.dart';
import 'package:weider/core/managers/image_manager.dart';
import 'package:weider/features/sync/domain/models/sync_manifest.dart';
import 'package:weider/features/sync/domain/repositories/nearby_transport.dart';
import 'package:weider/features/sync/domain/services/sync_merge_engine.dart';
import 'package:weider/features/user/data/data_sources/user_local_data_source.dart';

enum SyncCoordinatorStep {
  sendingManifest,
  mergingRecords,
  transferringImages,
  completing,
}

class SyncProgress extends Equatable {
  final SyncCoordinatorStep step;
  final int imagesReceived;
  final int imagesExpected;

  const SyncProgress({
    required this.step,
    this.imagesReceived = 0,
    this.imagesExpected = 0,
  });

  @override
  List<Object?> get props => [step, imagesReceived, imagesExpected];
}

class SyncSummary extends Equatable {
  final int added;
  final int updated;
  final int deleted;
  final int unchanged;
  final int imagesSynced;

  const SyncSummary({
    required this.added,
    required this.updated,
    required this.deleted,
    required this.unchanged,
    required this.imagesSynced,
  });

  @override
  List<Object?> get props => [added, updated, deleted, unchanged, imagesSynced];
}

typedef ImageExistsFn = Future<bool> Function(String imageName);
typedef GetImageFileFn = Future<File> Function(String imageName);
typedef SaveReceivedImageFn =
    Future<void> Function(String sourceFilePath, String imageName);

/// Orchestrates the two-way member & image sync protocol over [NearbyTransport].
class SyncCoordinator {
  static const String _typeManifestMeta = 'manifest_meta';
  static const String _typeImageRequest = 'image_request';
  static const String _typeImageMeta = 'image_meta';
  static const String _typeImagesDone = 'images_done';
  static const String _typeSyncAck = 'sync_ack';

  final NearbyTransport _transport;
  final UserLocalDataSource _userLocalDataSource;
  final String Function() _deviceIdProvider;
  final ImageExistsFn _imageExists;
  final GetImageFileFn _getImageFile;
  final SaveReceivedImageFn _saveReceivedImage;
  final Duration _ackGraceDuration;

  SyncCoordinator({
    required NearbyTransport transport,
    required UserLocalDataSource userLocalDataSource,
    String Function()? deviceIdProvider,
    ImageExistsFn? imageExists,
    GetImageFileFn? getImageFile,
    SaveReceivedImageFn? saveReceivedImage,
    Duration ackGraceDuration = const Duration(seconds: 2),
  }) : _transport = transport,
       _userLocalDataSource = userLocalDataSource,
       _deviceIdProvider = deviceIdProvider ?? (() => const Uuid().v4()),
       _imageExists = imageExists ?? ImageManager.exists,
       _getImageFile =
           getImageFile ?? ((name) async => ImageManager.getImageFile(name)),
       _saveReceivedImage = saveReceivedImage ?? _defaultSaveReceivedImage,
       _ackGraceDuration = ackGraceDuration;

  static Future<void> _defaultSaveReceivedImage(
    String sourceFilePath,
    String imageName,
  ) async {
    final safeName = p.basename(imageName);
    if (safeName != imageName || safeName.isEmpty) {
      throw ArgumentError.value(imageName, 'imageName', 'Invalid image name');
    }
    final destPath = ImageManager.getImagePath(safeName);
    final sourceFile = File(sourceFilePath);
    if (!await sourceFile.exists()) return;
    await sourceFile.copy(destPath);
    try {
      await sourceFile.delete();
    } catch (_) {
      // Ignore cleanup errors for cache files.
    }
  }

  /// Runs a complete two-way sync session with [endpointId] once connected.
  Future<SyncSummary> runSync({
    required String endpointId,
    required String deviceName,
    void Function(SyncProgress progress)? onProgress,
  }) async {
    final tempDir = await Directory.systemTemp.createTemp('weider_sync_');
    final session = _SyncSessionState(
      endpointId: endpointId,
      tempDir: tempDir,
      onProgress: onProgress,
    );

    final completer = Completer<SyncSummary>();
    var queue = Future<void>.value();
    StreamSubscription<NearbySyncEvent>? sub;
    Timer? ackGraceTimer;

    void finishWithError(Object error) {
      ackGraceTimer?.cancel();
      if (!completer.isCompleted) {
        completer.completeError(error);
      }
    }

    Future<void> tryComplete() async {
      if (completer.isCompleted) return;
      final localDone =
          session.manifestMerged &&
          session.remoteImagesDone &&
          session.receivedImageNames.containsAll(session.expectedSentImages);

      if (localDone && !session.sentAck) {
        session.sentAck = true;
        onProgress?.call(
          SyncProgress(
            step: SyncCoordinatorStep.completing,
            imagesReceived: session.imagesSynced,
            imagesExpected: session.expectedSentImages.length,
          ),
        );
        await _sendControlJson(endpointId, {'type': _typeSyncAck});
      }

      final bothDone = localDone && session.sentAllRequestedImages;
      if (bothDone && session.remoteAcked) {
        ackGraceTimer?.cancel();
        if (!completer.isCompleted) {
          completer.complete(session.buildSummary());
        }
      } else if (bothDone && ackGraceTimer == null) {
        ackGraceTimer = Timer(_ackGraceDuration, () {
          if (!completer.isCompleted) {
            completer.complete(session.buildSummary());
          }
        });
      }
    }

    Future<void> handlePairedFile(
      Map<String, dynamic> meta,
      String filePath,
    ) async {
      final type = meta['type'] as String?;
      if (type == _typeManifestMeta) {
        await _handleRemoteManifestFile(session, filePath);
      } else if (type == _typeImageMeta) {
        final imageName = meta['imageName'] as String? ?? '';
        await _handleRemoteImageFile(session, imageName, filePath);
      }
      await tryComplete();
    }

    Future<void> processEvent(NearbySyncEvent event) async {
      if (completer.isCompleted) return;

      switch (event) {
        case BytesReceivedEvent(:final endpointId, :final bytes)
            when endpointId == session.endpointId:
          final decoded = jsonDecode(utf8.decode(bytes));
          if (decoded is! Map) return;
          final msg = Map<String, dynamic>.from(decoded);
          final type = msg['type'] as String?;

          switch (type) {
            case _typeManifestMeta:
            case _typeImageMeta:
              final payloadId = msg['payloadId'] as String? ?? '';
              final receivedPath = session.receivedFilesByPayloadId.remove(
                payloadId,
              );
              if (receivedPath != null) {
                await handlePairedFile(msg, receivedPath);
              } else {
                session.pendingFileMetas[payloadId] = msg;
              }
            case _typeImageRequest:
              final rawNames =
                  (msg['imageNames'] as List<dynamic>?) ?? const [];
              final imageNames = rawNames.map((e) => e.toString()).toList();
              await _handleImageRequest(session, imageNames);
              await tryComplete();
            case _typeImagesDone:
              final rawSent =
                  (msg['sentImageNames'] as List<dynamic>?) ?? const [];
              session.expectedSentImages.addAll(
                rawSent.map((e) => e.toString()).where((e) => e.isNotEmpty),
              );
              session.remoteImagesDone = true;
              await tryComplete();
            case _typeSyncAck:
              session.remoteAcked = true;
              await tryComplete();
          }

        case FileReceivedEvent(
              :final endpointId,
              :final payloadId,
              :final filePath,
            )
            when endpointId == session.endpointId:
          session.trackedReceivedTempFiles.add(filePath);
          final meta = session.pendingFileMetas.remove(payloadId);
          if (meta != null) {
            await handlePairedFile(meta, filePath);
          } else {
            session.receivedFilesByPayloadId[payloadId] = filePath;
          }

        case DisconnectedEvent(:final endpointId)
            when endpointId == session.endpointId:
          final localAndSentDone =
              session.manifestMerged &&
              session.remoteImagesDone &&
              session.receivedImageNames.containsAll(
                session.expectedSentImages,
              ) &&
              session.sentAllRequestedImages;
          if (localAndSentDone) {
            ackGraceTimer?.cancel();
            if (!completer.isCompleted) {
              completer.complete(session.buildSummary());
            }
          } else {
            finishWithError(
              StateError('Peer disconnected before sync completed.'),
            );
          }

        case TransportErrorEvent(:final message, :final endpointId)
            when endpointId == null || endpointId == session.endpointId:
          finishWithError(StateError(message));

        default:
          break;
      }
    }

    sub = _transport.events.listen(
      (event) {
        queue = queue.then((_) => processEvent(event)).catchError((Object e) {
          finishWithError(e);
        });
      },
      onError: (Object e) {
        finishWithError(e);
      },
    );

    try {
      onProgress?.call(
        const SyncProgress(step: SyncCoordinatorStep.sendingManifest),
      );
      await _sendLocalManifest(session, deviceName);
      return await completer.future;
    } finally {
      ackGraceTimer?.cancel();
      await sub.cancel();
      await _cleanupSessionFiles(session);
    }
  }

  Future<void> _sendLocalManifest(
    _SyncSessionState session,
    String deviceName,
  ) async {
    final localResult = await _userLocalDataSource
        .getAllUsersIncludingDeleted();
    final localUsers = localResult.match((err) => throw err, (users) => users);

    final payload = SyncPayload.fromUsers(
      deviceId: _deviceIdProvider(),
      deviceName: deviceName,
      users: localUsers,
    );

    final manifestFile = File(p.join(session.tempDir.path, 'manifest.json'));
    await manifestFile.writeAsString(payload.toJsonString(), flush: true);

    final payloadId = await _transport.sendFile(
      endpointId: session.endpointId,
      filePath: manifestFile.path,
    );
    await _sendControlJson(session.endpointId, {
      'type': _typeManifestMeta,
      'payloadId': payloadId,
    });
  }

  Future<void> _handleRemoteManifestFile(
    _SyncSessionState session,
    String filePath,
  ) async {
    session.onProgress?.call(
      const SyncProgress(step: SyncCoordinatorStep.mergingRecords),
    );

    final file = File(filePath);
    final rawJson = await file.readAsString();
    final remotePayload = SyncPayload.fromJsonString(rawJson);

    final localResult = await _userLocalDataSource
        .getAllUsersIncludingDeleted();
    final localUsersList = localResult.match(
      (err) => throw err,
      (users) => users,
    );
    final localUsersMap = {for (final u in localUsersList) u.id: u};

    final existingLocalImages = <String>{};
    for (final remoteUser in remotePayload.users) {
      if (remoteUser.isDeleted) continue;
      final imageName = remoteUser.imageName?.trim();
      if (imageName == null || imageName.isEmpty) continue;
      if (await _imageExists(imageName)) {
        existingLocalImages.add(imageName);
      }
    }

    final mergeResult = SyncMergeEngine.merge(
      localUsers: localUsersMap,
      remoteUsers: remotePayload.usersById,
      existingLocalImageNames: existingLocalImages,
    );

    if (mergeResult.usersToSaveLocally.isNotEmpty) {
      final storeRes = await _userLocalDataSource.storeUsers(
        users: mergeResult.usersToSaveLocally,
        preserveUpdatedAt: true,
      );
      storeRes.match((err) => throw err, (_) {});
    }

    session.added = mergeResult.added;
    session.updated = mergeResult.updated;
    session.deleted = mergeResult.deleted;
    session.unchanged = mergeResult.unchanged;
    session.manifestMerged = true;

    final missingImages = <String>[];
    for (final name in mergeResult.missingImageNamesToRequest) {
      if (!(await _imageExists(name))) {
        missingImages.add(name);
      }
    }
    session.requestedImagesCount = missingImages.length;

    session.onProgress?.call(
      SyncProgress(
        step: SyncCoordinatorStep.transferringImages,
        imagesReceived: 0,
        imagesExpected: missingImages.length,
      ),
    );

    await _sendControlJson(session.endpointId, {
      'type': _typeImageRequest,
      'imageNames': missingImages,
    });

    await _tryDeleteFile(filePath);
  }

  Future<void> _handleImageRequest(
    _SyncSessionState session,
    List<String> requestedImageNames,
  ) async {
    final sentImageNames = <String>[];

    for (final rawName in requestedImageNames) {
      final safeName = p.basename(rawName);
      if (safeName != rawName || safeName.isEmpty) continue;
      if (!(await _imageExists(safeName))) continue;

      final imageFile = await _getImageFile(safeName);
      if (!await imageFile.exists()) continue;

      final payloadId = await _transport.sendFile(
        endpointId: session.endpointId,
        filePath: imageFile.path,
      );
      await _sendControlJson(session.endpointId, {
        'type': _typeImageMeta,
        'payloadId': payloadId,
        'imageName': safeName,
      });
      sentImageNames.add(safeName);
    }

    await _sendControlJson(session.endpointId, {
      'type': _typeImagesDone,
      'sentImageNames': sentImageNames,
    });
    session.sentAllRequestedImages = true;
  }

  Future<void> _handleRemoteImageFile(
    _SyncSessionState session,
    String imageName,
    String filePath,
  ) async {
    final safeName = p.basename(imageName);
    if (safeName == imageName && safeName.isNotEmpty) {
      await _saveReceivedImage(filePath, safeName);
      session.receivedImageNames.add(safeName);
      session.imagesSynced++;
      session.onProgress?.call(
        SyncProgress(
          step: SyncCoordinatorStep.transferringImages,
          imagesReceived: session.imagesSynced,
          imagesExpected: session.expectedSentImages.isNotEmpty
              ? session.expectedSentImages.length
              : session.requestedImagesCount,
        ),
      );
    }
    await _tryDeleteFile(filePath);
  }

  Future<void> _sendControlJson(
    String endpointId,
    Map<String, dynamic> payload,
  ) async {
    final bytes = Uint8List.fromList(utf8.encode(jsonEncode(payload)));
    await _transport.sendBytes(endpointId: endpointId, bytes: bytes);
  }

  Future<void> _cleanupSessionFiles(_SyncSessionState session) async {
    for (final path in session.trackedReceivedTempFiles) {
      await _tryDeleteFile(path);
    }
    try {
      if (await session.tempDir.exists()) {
        await session.tempDir.delete(recursive: true);
      }
    } catch (_) {
      // Ignore cleanup errors.
    }
  }

  Future<void> _tryDeleteFile(String path) async {
    try {
      final file = File(path);
      if (await file.exists()) {
        await file.delete();
      }
    } catch (_) {
      // Ignore cleanup errors.
    }
  }
}

class _SyncSessionState {
  final String endpointId;
  final Directory tempDir;
  final void Function(SyncProgress progress)? onProgress;

  final Map<String, Map<String, dynamic>> pendingFileMetas = {};
  final Map<String, String> receivedFilesByPayloadId = {};
  final Set<String> trackedReceivedTempFiles = {};
  final Set<String> expectedSentImages = {};
  final Set<String> receivedImageNames = {};

  bool manifestMerged = false;
  bool sentAllRequestedImages = false;
  bool remoteImagesDone = false;
  bool sentAck = false;
  bool remoteAcked = false;

  int added = 0;
  int updated = 0;
  int deleted = 0;
  int unchanged = 0;
  int imagesSynced = 0;
  int requestedImagesCount = 0;

  _SyncSessionState({
    required this.endpointId,
    required this.tempDir,
    this.onProgress,
  });

  SyncSummary buildSummary() => SyncSummary(
    added: added,
    updated: updated,
    deleted: deleted,
    unchanged: unchanged,
    imagesSynced: imagesSynced,
  );
}
