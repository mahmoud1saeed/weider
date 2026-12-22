import 'package:weider/features/sync/data/sync_protocol_messages.dart';
import 'package:weider/features/sync/data/sync_session_handlers.dart';
import 'package:weider/features/sync/data/sync_session_state.dart';

/// Dispatches decoded control messages onto session state and transfer handlers.
Future<void> dispatchSyncControlMessage({
  required SyncSessionState session,
  required Map<String, dynamic> msg,
  required SyncSessionHandlers handlers,
  required Future<void> Function(Map<String, dynamic>, String) handlePairedFile,
  required Future<void> Function() tryComplete,
}) async {
  switch (msg['type'] as String?) {
    case SyncProtocolMessages.typeManifestMeta:
    case SyncProtocolMessages.typeImageMeta:
      final payloadId = msg['payloadId'] as String? ?? '';
      final path = session.receivedFilesByPayloadId.remove(payloadId);
      if (path != null) {
        await handlePairedFile(msg, path);
      } else {
        session.pendingFileMetas[payloadId] = msg;
      }
    case SyncProtocolMessages.typeImageRequest:
      final names = SyncProtocolMessages.parseStringList(msg['imageNames']);
      await handlers.handleImageRequest(session, names);
      await tryComplete();
    case SyncProtocolMessages.typeImagesDone:
      session.expectedSentImages.addAll(
        SyncProtocolMessages.parseStringList(
          msg['sentImageNames'],
          skipEmpty: true,
        ),
      );
      session.remoteImagesDone = true;
      await tryComplete();
    case SyncProtocolMessages.typeSyncAck:
      session.remoteAcked = true;
      await tryComplete();
  }
}
