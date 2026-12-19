import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:weider/features/sync/domain/repositories/nearby_transport.dart';

/// Android Nearby Connections transport backed by MethodChannel/EventChannel.
class MethodChannelNearbyTransport implements NearbyTransport {
  static const String methodChannelName = 'com.weider/nearby_sync';
  static const String eventChannelName = 'com.weider/nearby_sync_events';

  final MethodChannel _methodChannel;
  final EventChannel _eventChannel;
  Stream<NearbySyncEvent>? _broadcastEvents;

  MethodChannelNearbyTransport({
    MethodChannel? methodChannel,
    EventChannel? eventChannel,
  }) : _methodChannel = methodChannel ?? const MethodChannel(methodChannelName),
       _eventChannel = eventChannel ?? const EventChannel(eventChannelName);

  @override
  bool get isSupported => Platform.isAndroid;

  @override
  Stream<NearbySyncEvent> get events {
    if (!isSupported) return const Stream.empty();
    return _broadcastEvents ??= _eventChannel
        .receiveBroadcastStream()
        .map(_parseEvent)
        .where((event) => event != null)
        .cast<NearbySyncEvent>()
        .asBroadcastStream();
  }

  @override
  Future<bool> requestPermissions() async {
    if (!isSupported) return false;
    final granted = await _methodChannel.invokeMethod<bool>(
      'requestPermissions',
    );
    return granted ?? false;
  }

  @override
  Future<void> startAdvertising(String deviceName) async {
    _ensureSupported();
    await _methodChannel.invokeMethod<void>('startAdvertising', {
      'deviceName': deviceName,
    });
  }

  @override
  Future<void> startDiscovery() async {
    _ensureSupported();
    await _methodChannel.invokeMethod<void>('startDiscovery');
  }

  @override
  Future<void> stopAll() async {
    if (!isSupported) return;
    await _methodChannel.invokeMethod<void>('stopAll');
  }

  @override
  Future<void> connectToEndpoint({
    required String endpointId,
    required String deviceName,
  }) async {
    _ensureSupported();
    await _methodChannel.invokeMethod<void>('connectToEndpoint', {
      'endpointId': endpointId,
      'deviceName': deviceName,
    });
  }

  @override
  Future<void> acceptConnection(String endpointId) async {
    _ensureSupported();
    await _methodChannel.invokeMethod<void>('acceptConnection', {
      'endpointId': endpointId,
    });
  }

  @override
  Future<void> rejectConnection(String endpointId) async {
    _ensureSupported();
    await _methodChannel.invokeMethod<void>('rejectConnection', {
      'endpointId': endpointId,
    });
  }

  @override
  Future<String> sendBytes({
    required String endpointId,
    required Uint8List bytes,
  }) async {
    _ensureSupported();
    final payloadId = await _methodChannel.invokeMethod<String>('sendBytes', {
      'endpointId': endpointId,
      'bytes': bytes,
    });
    return payloadId ?? '';
  }

  @override
  Future<String> sendFile({
    required String endpointId,
    required String filePath,
  }) async {
    _ensureSupported();
    final payloadId = await _methodChannel.invokeMethod<String>('sendFile', {
      'endpointId': endpointId,
      'filePath': filePath,
    });
    return payloadId ?? '';
  }

  @override
  Future<void> dispose() async {
    await stopAll();
  }

  void _ensureSupported() {
    if (!isSupported) {
      throw UnsupportedError(
        'Nearby sync is only supported on Android devices.',
      );
    }
  }

  NearbySyncEvent? _parseEvent(dynamic raw) {
    if (raw is! Map) return null;
    final map = Map<String, dynamic>.from(raw);
    final type = map['type'] as String?;

    switch (type) {
      case 'endpointFound':
        return EndpointFoundEvent(
          endpointId: map['endpointId'] as String? ?? '',
          endpointName: map['endpointName'] as String? ?? '',
        );
      case 'endpointLost':
        return EndpointLostEvent(
          endpointId: map['endpointId'] as String? ?? '',
        );
      case 'connectionInitiated':
        return ConnectionInitiatedEvent(
          endpointId: map['endpointId'] as String? ?? '',
          endpointName: map['endpointName'] as String? ?? '',
          authenticationDigits: map['authenticationDigits'] as String? ?? '',
          isIncoming: map['isIncomingConnection'] as bool? ?? false,
        );
      case 'connectionResult':
        return ConnectionResultEvent(
          endpointId: map['endpointId'] as String? ?? '',
          isSuccess: map['isSuccess'] as bool? ?? false,
          statusMessage: map['statusMessage'] as String?,
        );
      case 'disconnected':
        return DisconnectedEvent(
          endpointId: map['endpointId'] as String? ?? '',
        );
      case 'bytesReceived':
        final rawBytes = map['bytes'];
        final bytes = rawBytes is Uint8List
            ? rawBytes
            : Uint8List.fromList(List<int>.from(rawBytes as List));
        return BytesReceivedEvent(
          endpointId: map['endpointId'] as String? ?? '',
          payloadId: map['payloadId'] as String? ?? '',
          bytes: bytes,
        );
      case 'fileReceived':
        return FileReceivedEvent(
          endpointId: map['endpointId'] as String? ?? '',
          payloadId: map['payloadId'] as String? ?? '',
          filePath: map['filePath'] as String? ?? '',
        );
      case 'transferProgress':
        return TransferProgressEvent(
          endpointId: map['endpointId'] as String? ?? '',
          payloadId: map['payloadId'] as String? ?? '',
          bytesTransferred: (map['bytesTransferred'] as num?)?.toInt() ?? 0,
          totalBytes: (map['totalBytes'] as num?)?.toInt() ?? 0,
          status: map['status'] as String? ?? 'unknown',
        );
      case 'error':
        return TransportErrorEvent(
          message: map['message'] as String? ?? 'Unknown transport error',
          endpointId: map['endpointId'] as String?,
          payloadId: map['payloadId'] as String?,
        );
      default:
        return null;
    }
  }
}
