import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:weider/features/sync/data/sync_coordinator.dart';
import 'package:weider/features/sync/domain/repositories/nearby_transport.dart';

part 'sync_state.dart';

class SyncCubit extends Cubit<SyncState> {
  final NearbyTransport _transport;
  final SyncCoordinator _coordinator;
  final String _deviceName;

  StreamSubscription<NearbySyncEvent>? _eventsSub;
  bool _syncInFlight = false;

  SyncCubit({
    required NearbyTransport transport,
    required SyncCoordinator coordinator,
    String deviceName = 'Weider Coach',
  }) : _transport = transport,
       _coordinator = coordinator,
       _deviceName = deviceName,
       super(
         SyncState(
           phase: transport.isSupported
               ? SyncPhase.idle
               : SyncPhase.unsupported,
         ),
       ) {
    if (_transport.isSupported) {
      _eventsSub = _transport.events.listen(_onTransportEvent);
    }
  }

  Future<void> startAdvertising() async {
    if (!_transport.isSupported) {
      emit(state.copyWith(phase: SyncPhase.unsupported));
      return;
    }
    emit(
      state.copyWith(
        phase: SyncPhase.requestingPermissions,
        discoveredEndpoints: const [],
        clearError: true,
        clearPendingConnection: true,
        clearSummary: true,
      ),
    );

    try {
      final granted = await _transport.requestPermissions();
      if (!granted) {
        emit(
          state.copyWith(
            phase: SyncPhase.error,
            errorKind: SyncErrorKind.permissionDenied,
          ),
        );
        return;
      }

      await _transport.startAdvertising(_deviceName);
      emit(state.copyWith(phase: SyncPhase.advertising));
    } catch (e) {
      emit(
        state.copyWith(
          phase: SyncPhase.error,
          errorKind: SyncErrorKind.general,
          errorMessage: e.toString(),
        ),
      );
    }
  }

  Future<void> startDiscovery() async {
    if (!_transport.isSupported) {
      emit(state.copyWith(phase: SyncPhase.unsupported));
      return;
    }
    emit(
      state.copyWith(
        phase: SyncPhase.requestingPermissions,
        discoveredEndpoints: const [],
        clearError: true,
        clearPendingConnection: true,
        clearSummary: true,
      ),
    );

    try {
      final granted = await _transport.requestPermissions();
      if (!granted) {
        emit(
          state.copyWith(
            phase: SyncPhase.error,
            errorKind: SyncErrorKind.permissionDenied,
          ),
        );
        return;
      }

      await _transport.startDiscovery();
      emit(state.copyWith(phase: SyncPhase.discovering));
    } catch (e) {
      emit(
        state.copyWith(
          phase: SyncPhase.error,
          errorKind: SyncErrorKind.general,
          errorMessage: e.toString(),
        ),
      );
    }
  }

  Future<void> connectToEndpoint(DiscoveredEndpoint endpoint) async {
    emit(
      state.copyWith(
        phase: SyncPhase.connecting,
        targetEndpointName: endpoint.endpointName,
        clearError: true,
      ),
    );
    try {
      await _transport.connectToEndpoint(
        endpointId: endpoint.endpointId,
        deviceName: _deviceName,
      );
    } catch (e) {
      emit(
        state.copyWith(
          phase: SyncPhase.error,
          errorKind: SyncErrorKind.general,
          errorMessage: e.toString(),
        ),
      );
    }
  }

  Future<void> acceptPin() async {
    final pending = state.pendingConnection;
    if (pending == null) return;
    emit(
      state.copyWith(
        phase: SyncPhase.connecting,
        targetEndpointName: pending.endpointName,
        clearPendingConnection: true,
      ),
    );
    try {
      await _transport.acceptConnection(pending.endpointId);
    } catch (e) {
      emit(
        state.copyWith(
          phase: SyncPhase.error,
          errorKind: SyncErrorKind.general,
          errorMessage: e.toString(),
        ),
      );
    }
  }

  Future<void> rejectPin() async {
    final pending = state.pendingConnection;
    if (pending != null) {
      try {
        await _transport.rejectConnection(pending.endpointId);
      } catch (_) {}
    }
    await stopAndReset();
  }

  Future<void> stopAndReset() async {
    _syncInFlight = false;
    try {
      await _transport.stopAll();
    } catch (_) {}
    if (isClosed) return;
    emit(
      SyncState(
        phase: _transport.isSupported ? SyncPhase.idle : SyncPhase.unsupported,
      ),
    );
  }

  void _onTransportEvent(NearbySyncEvent event) {
    if (isClosed) return;
    switch (event) {
      case EndpointFoundEvent(:final endpointId, :final endpointName):
        final exists = state.discoveredEndpoints.any(
          (e) => e.endpointId == endpointId,
        );
        if (exists) return;
        emit(
          state.copyWith(
            discoveredEndpoints: [
              ...state.discoveredEndpoints,
              DiscoveredEndpoint(
                endpointId: endpointId,
                endpointName: endpointName,
              ),
            ],
          ),
        );

      case EndpointLostEvent(:final endpointId):
        emit(
          state.copyWith(
            discoveredEndpoints: state.discoveredEndpoints
                .where((e) => e.endpointId != endpointId)
                .toList(growable: false),
          ),
        );

      case ConnectionInitiatedEvent():
        emit(
          state.copyWith(
            phase: SyncPhase.awaitingPinConfirmation,
            pendingConnection: event,
            targetEndpointName: event.endpointName,
          ),
        );

      case ConnectionResultEvent(:final endpointId, :final isSuccess):
        if (isSuccess) {
          _beginSync(endpointId);
        } else {
          emit(
            state.copyWith(
              phase: SyncPhase.error,
              errorKind: SyncErrorKind.general,
              errorMessage: event.statusMessage ?? 'Connection failed',
              clearPendingConnection: true,
            ),
          );
        }

      case DisconnectedEvent():
        if (!_syncInFlight &&
            state.phase != SyncPhase.completed &&
            state.phase != SyncPhase.idle &&
            state.phase != SyncPhase.error) {
          emit(
            state.copyWith(
              phase: SyncPhase.error,
              errorKind: SyncErrorKind.general,
              errorMessage: 'Disconnected',
              clearPendingConnection: true,
            ),
          );
        }

      case TransportErrorEvent(:final message):
        if (!_syncInFlight && state.phase != SyncPhase.completed) {
          emit(
            state.copyWith(
              phase: SyncPhase.error,
              errorKind: SyncErrorKind.general,
              errorMessage: message,
              clearPendingConnection: true,
            ),
          );
        }

      case BytesReceivedEvent():
      case FileReceivedEvent():
      case TransferProgressEvent():
        break;
    }
  }

  Future<void> _beginSync(String endpointId) async {
    if (_syncInFlight) return;
    _syncInFlight = true;
    emit(
      state.copyWith(
        phase: SyncPhase.syncing,
        clearPendingConnection: true,
        progress: const SyncProgress(step: SyncCoordinatorStep.sendingManifest),
      ),
    );

    try {
      final summary = await _coordinator.runSync(
        endpointId: endpointId,
        deviceName: _deviceName,
        onProgress: (progress) {
          if (!isClosed && state.phase == SyncPhase.syncing) {
            emit(state.copyWith(progress: progress));
          }
        },
      );
      _syncInFlight = false;
      try {
        await _transport.stopAll();
      } catch (_) {}
      if (!isClosed) {
        emit(
          state.copyWith(
            phase: SyncPhase.completed,
            summary: summary,
            clearProgress: true,
          ),
        );
      }
    } catch (e) {
      _syncInFlight = false;
      try {
        await _transport.stopAll();
      } catch (_) {}
      if (!isClosed) {
        emit(
          state.copyWith(
            phase: SyncPhase.error,
            errorKind: SyncErrorKind.general,
            errorMessage: e.toString(),
            clearProgress: true,
          ),
        );
      }
    }
  }

  @override
  Future<void> close() async {
    await _eventsSub?.cancel();
    try {
      await _transport.stopAll();
    } catch (_) {}
    return super.close();
  }
}
