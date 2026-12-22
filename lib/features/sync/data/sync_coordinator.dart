import 'dart:async';
import 'dart:io';

import 'package:uuid/uuid.dart';
import 'package:weider/features/sync/data/sync_control_router.dart';
import 'package:weider/features/sync/data/sync_file_transfer_handler.dart';
import 'package:weider/features/sync/data/sync_protocol_messages.dart';
import 'package:weider/features/sync/data/sync_session_handlers.dart';
import 'package:weider/features/sync/data/sync_session_state.dart';
import 'package:weider/features/sync/domain/repositories/nearby_transport.dart';
import 'package:weider/features/user/data/data_sources/user_local_data_source.dart';

export 'sync_file_transfer_handler.dart'
    show GetImageFileFn, ImageExistsFn, SaveReceivedImageFn;
export 'sync_session_state.dart'
    show SyncCoordinatorStep, SyncProgress, SyncSummary;

/// Orchestrates the two-way member & image sync protocol over [NearbyTransport].
class SyncCoordinator {
  final NearbyTransport _transport;
  final SyncFileTransferHandler _fileHandler;
  final SyncSessionHandlers _handlers;
  final Duration _ackGraceDuration;

  SyncCoordinator._({
    required NearbyTransport transport,
    required SyncFileTransferHandler fileHandler,
    required SyncSessionHandlers handlers,
    required Duration ackGraceDuration,
  }) : _transport = transport,
       _fileHandler = fileHandler,
       _handlers = handlers,
       _ackGraceDuration = ackGraceDuration;

  factory SyncCoordinator({
    required NearbyTransport transport,
    required UserLocalDataSource userLocalDataSource,
    String Function()? deviceIdProvider,
    ImageExistsFn? imageExists,
    GetImageFileFn? getImageFile,
    SaveReceivedImageFn? saveReceivedImage,
    SyncFileTransferHandler? fileHandler,
    Duration ackGraceDuration = const Duration(seconds: 2),
  }) {
    final resolvedFiles =
        fileHandler ??
        SyncFileTransferHandler(
          imageExists: imageExists,
          getImageFile: getImageFile,
          saveReceivedImage: saveReceivedImage,
        );
    return SyncCoordinator._(
      transport: transport,
      fileHandler: resolvedFiles,
      handlers: SyncSessionHandlers(
        transport: transport,
        userLocalDataSource: userLocalDataSource,
        deviceIdProvider: deviceIdProvider ?? (() => const Uuid().v4()),
        fileHandler: resolvedFiles,
      ),
      ackGraceDuration: ackGraceDuration,
    );
  }

  /// Runs a complete two-way sync session with [endpointId] once connected.
  Future<SyncSummary> runSync({
    required String endpointId,
    required String deviceName,
    void Function(SyncProgress progress)? onProgress,
  }) async {
    final tempDir = await Directory.systemTemp.createTemp('weider_sync_');
    final session = SyncSessionState(
      endpointId: endpointId,
      tempDir: tempDir,
      onProgress: onProgress,
    );
    final completer = Completer<SyncSummary>();
    var queue = Future<void>.value();
    Timer? ackGraceTimer;

    void finishError(Object error) {
      ackGraceTimer?.cancel();
      if (!completer.isCompleted) completer.completeError(error);
    }

    void finishSuccess() {
      ackGraceTimer?.cancel();
      if (!completer.isCompleted) completer.complete(session.buildSummary());
    }

    Future<void> tryComplete() async {
      if (completer.isCompleted) return;
      if (session.localDone && !session.sentAck) {
        session.sentAck = true;
        onProgress?.call(
          SyncProgress(
            step: SyncCoordinatorStep.completing,
            imagesReceived: session.imagesSynced,
            imagesExpected: session.expectedSentImages.length,
          ),
        );
        await _handlers.sendJson(endpointId, SyncProtocolMessages.syncAck());
      }
      if (session.localAndSentDone && session.remoteAcked) {
        finishSuccess();
      } else if (session.localAndSentDone && ackGraceTimer == null) {
        ackGraceTimer = Timer(_ackGraceDuration, finishSuccess);
      }
    }

    Future<void> handlePairedFile(
      Map<String, dynamic> meta,
      String path,
    ) async {
      final type = meta['type'] as String?;
      if (type == SyncProtocolMessages.typeManifestMeta) {
        await _handlers.handleRemoteManifestFile(session, path);
      } else if (type == SyncProtocolMessages.typeImageMeta) {
        await _handlers.handleRemoteImageFile(
          session,
          meta['imageName'] as String? ?? '',
          path,
        );
      }
      await tryComplete();
    }

    Future<void> processEvent(NearbySyncEvent event) async {
      if (completer.isCompleted) return;
      switch (event) {
        case BytesReceivedEvent(:final endpointId, :final bytes)
            when endpointId == session.endpointId:
          final msg = SyncProtocolMessages.decodeControlMessage(bytes);
          if (msg == null) return;
          await dispatchSyncControlMessage(
            session: session,
            msg: msg,
            handlers: _handlers,
            handlePairedFile: handlePairedFile,
            tryComplete: tryComplete,
          );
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
          if (session.localAndSentDone) {
            finishSuccess();
          } else {
            finishError(StateError('Peer disconnected before sync completed.'));
          }
        case TransportErrorEvent(:final message, :final endpointId)
            when endpointId == null || endpointId == session.endpointId:
          finishError(StateError(message));
        default:
          break;
      }
    }

    final sub = _transport.events.listen(
      (e) => queue = queue.then((_) => processEvent(e)).catchError(finishError),
      onError: finishError,
    );

    try {
      onProgress?.call(
        const SyncProgress(step: SyncCoordinatorStep.sendingManifest),
      );
      await _handlers.sendLocalManifest(session, deviceName);
      return await completer.future;
    } finally {
      ackGraceTimer?.cancel();
      await sub.cancel();
      await _fileHandler.cleanupSessionFiles(
        trackedFiles: session.trackedReceivedTempFiles,
        tempDir: session.tempDir,
      );
    }
  }
}
