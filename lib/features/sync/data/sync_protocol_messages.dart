import 'dart:convert';
import 'dart:typed_data';

/// Wire-protocol message encoding and decoding helpers for Nearby sync.
class SyncProtocolMessages {
  static const String typeManifestMeta = 'manifest_meta';
  static const String typeImageRequest = 'image_request';
  static const String typeImageMeta = 'image_meta';
  static const String typeImagesDone = 'images_done';
  static const String typeSyncAck = 'sync_ack';

  const SyncProtocolMessages._();

  static Map<String, dynamic>? decodeControlMessage(Uint8List bytes) {
    final decoded = jsonDecode(utf8.decode(bytes));
    if (decoded is! Map) return null;
    return Map<String, dynamic>.from(decoded);
  }

  static Uint8List encodeControlJson(Map<String, dynamic> payload) {
    return Uint8List.fromList(utf8.encode(jsonEncode(payload)));
  }

  static Map<String, dynamic> manifestMeta(String payloadId) => {
    'type': typeManifestMeta,
    'payloadId': payloadId,
  };

  static Map<String, dynamic> imageRequest(List<String> imageNames) => {
    'type': typeImageRequest,
    'imageNames': imageNames,
  };

  static Map<String, dynamic> imageMeta({
    required String payloadId,
    required String imageName,
  }) => {'type': typeImageMeta, 'payloadId': payloadId, 'imageName': imageName};

  static Map<String, dynamic> imagesDone(List<String> sentImageNames) => {
    'type': typeImagesDone,
    'sentImageNames': sentImageNames,
  };

  static Map<String, dynamic> syncAck() => {'type': typeSyncAck};

  static List<String> parseStringList(dynamic raw, {bool skipEmpty = false}) {
    final list = (raw as List<dynamic>?) ?? const [];
    final mapped = list.map((e) => e.toString());
    return (skipEmpty ? mapped.where((e) => e.isNotEmpty) : mapped).toList();
  }
}
