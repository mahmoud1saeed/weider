part of 'sync_cubit.dart';

enum SyncPhase {
  idle,
  unsupported,
  requestingPermissions,
  advertising,
  discovering,
  connecting,
  awaitingPinConfirmation,
  syncing,
  completed,
  error,
}

enum SyncErrorKind { permissionDenied, general }

class SyncState extends Equatable {
  final SyncPhase phase;
  final List<DiscoveredEndpoint> discoveredEndpoints;
  final ConnectionInitiatedEvent? pendingConnection;
  final String? targetEndpointName;
  final SyncProgress? progress;
  final SyncSummary? summary;
  final SyncErrorKind? errorKind;
  final String? errorMessage;

  const SyncState({
    this.phase = SyncPhase.idle,
    this.discoveredEndpoints = const [],
    this.pendingConnection,
    this.targetEndpointName,
    this.progress,
    this.summary,
    this.errorKind,
    this.errorMessage,
  });

  SyncState copyWith({
    SyncPhase? phase,
    List<DiscoveredEndpoint>? discoveredEndpoints,
    ConnectionInitiatedEvent? pendingConnection,
    bool clearPendingConnection = false,
    String? targetEndpointName,
    bool clearTargetEndpointName = false,
    SyncProgress? progress,
    bool clearProgress = false,
    SyncSummary? summary,
    bool clearSummary = false,
    SyncErrorKind? errorKind,
    String? errorMessage,
    bool clearError = false,
  }) {
    return SyncState(
      phase: phase ?? this.phase,
      discoveredEndpoints: discoveredEndpoints ?? this.discoveredEndpoints,
      pendingConnection: clearPendingConnection
          ? null
          : (pendingConnection ?? this.pendingConnection),
      targetEndpointName: clearTargetEndpointName
          ? null
          : (targetEndpointName ?? this.targetEndpointName),
      progress: clearProgress ? null : (progress ?? this.progress),
      summary: clearSummary ? null : (summary ?? this.summary),
      errorKind: clearError ? null : (errorKind ?? this.errorKind),
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => [
    phase,
    discoveredEndpoints,
    pendingConnection,
    targetEndpointName,
    progress,
    summary,
    errorKind,
    errorMessage,
  ];
}
