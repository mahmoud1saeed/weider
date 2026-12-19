import 'dart:typed_data';

import 'package:equatable/equatable.dart';

/// Represents a peer discovered via Nearby Connections.
class DiscoveredEndpoint extends Equatable {
  final String endpointId;
  final String endpointName;

  const DiscoveredEndpoint({
    required this.endpointId,
    required this.endpointName,
  });

  @override
  List<Object?> get props => [endpointId, endpointName];
}

/// Sealed events emitted by a [NearbyTransport].
sealed class NearbySyncEvent extends Equatable {
  const NearbySyncEvent();

  @override
  List<Object?> get props => [];
}

final class EndpointFoundEvent extends NearbySyncEvent {
  final String endpointId;
  final String endpointName;

  const EndpointFoundEvent({
    required this.endpointId,
    required this.endpointName,
  });

  @override
  List<Object?> get props => [endpointId, endpointName];
}

final class EndpointLostEvent extends NearbySyncEvent {
  final String endpointId;

  const EndpointLostEvent({required this.endpointId});

  @override
  List<Object?> get props => [endpointId];
}

final class ConnectionInitiatedEvent extends NearbySyncEvent {
  final String endpointId;
  final String endpointName;
  final String authenticationDigits;
  final bool isIncoming;

  const ConnectionInitiatedEvent({
    required this.endpointId,
    required this.endpointName,
    required this.authenticationDigits,
    required this.isIncoming,
  });

  @override
  List<Object?> get props => [
    endpointId,
    endpointName,
    authenticationDigits,
    isIncoming,
  ];
}

final class ConnectionResultEvent extends NearbySyncEvent {
  final String endpointId;
  final bool isSuccess;
  final String? statusMessage;

  const ConnectionResultEvent({
    required this.endpointId,
    required this.isSuccess,
    this.statusMessage,
  });

  @override
  List<Object?> get props => [endpointId, isSuccess, statusMessage];
}

final class DisconnectedEvent extends NearbySyncEvent {
  final String endpointId;

  const DisconnectedEvent({required this.endpointId});

  @override
  List<Object?> get props => [endpointId];
}

final class BytesReceivedEvent extends NearbySyncEvent {
  final String endpointId;
  final String payloadId;
  final Uint8List bytes;

  const BytesReceivedEvent({
    required this.endpointId,
    required this.payloadId,
    required this.bytes,
  });

  @override
  List<Object?> get props => [endpointId, payloadId, bytes];
}

final class FileReceivedEvent extends NearbySyncEvent {
  final String endpointId;
  final String payloadId;
  final String filePath;

  const FileReceivedEvent({
    required this.endpointId,
    required this.payloadId,
    required this.filePath,
  });

  @override
  List<Object?> get props => [endpointId, payloadId, filePath];
}

final class TransferProgressEvent extends NearbySyncEvent {
  final String endpointId;
  final String payloadId;
  final int bytesTransferred;
  final int totalBytes;
  final String status;

  const TransferProgressEvent({
    required this.endpointId,
    required this.payloadId,
    required this.bytesTransferred,
    required this.totalBytes,
    required this.status,
  });

  @override
  List<Object?> get props => [
    endpointId,
    payloadId,
    bytesTransferred,
    totalBytes,
    status,
  ];
}

final class TransportErrorEvent extends NearbySyncEvent {
  final String message;
  final String? endpointId;
  final String? payloadId;

  const TransportErrorEvent({
    required this.message,
    this.endpointId,
    this.payloadId,
  });

  @override
  List<Object?> get props => [message, endpointId, payloadId];
}

/// Platform-agnostic peer-to-peer transport abstraction for Nearby Sync.
abstract class NearbyTransport {
  bool get isSupported;

  Stream<NearbySyncEvent> get events;

  Future<bool> requestPermissions();

  Future<void> startAdvertising(String deviceName);

  Future<void> startDiscovery();

  Future<void> stopAll();

  Future<void> connectToEndpoint({
    required String endpointId,
    required String deviceName,
  });

  Future<void> acceptConnection(String endpointId);

  Future<void> rejectConnection(String endpointId);

  Future<String> sendBytes({
    required String endpointId,
    required Uint8List bytes,
  });

  Future<String> sendFile({
    required String endpointId,
    required String filePath,
  });

  Future<void> dispose();
}
