import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:weider/core/extension/localization_on_string.dart';
import 'package:weider/core/extension/text_style_on_context.dart';
import 'package:weider/core/theme/app_colors.dart';
import 'package:weider/core/theme/app_layout.dart';
import 'package:weider/features/sync/data/sync_coordinator.dart';
import 'package:weider/features/sync/domain/repositories/nearby_transport.dart';
import 'package:weider/features/sync/presentation/controllers/sync_cubit/sync_cubit.dart';
import 'package:weider/features/sync/presentation/widgets/discovered_devices_list.dart';
import 'package:weider/features/sync/presentation/widgets/sync_mode_selector.dart';
import 'package:weider/features/sync/presentation/widgets/sync_pin_dialog.dart';
import 'package:weider/features/sync/presentation/widgets/sync_progress_view.dart';
import 'package:weider/features/sync/presentation/widgets/sync_status_card.dart';
import 'package:weider/features/sync/presentation/widgets/sync_summary_card.dart';
import 'package:weider/features/sync/presentation/widgets/sync_waiting_view.dart';
import 'package:weider/features/user/presentation/controllers/user_cubit/user_cubit.dart';

class SyncScreen extends StatefulWidget {
  const SyncScreen({super.key});

  @override
  State<SyncScreen> createState() => _SyncScreenState();
}

class _SyncScreenState extends State<SyncScreen> {
  bool _pinDialogOpen = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          context.l10n.nearbySync,
          style: context.semiB18.copyWith(color: AppColors.white),
        ),
      ),
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: AppLayout.maxContentWidth,
            ),
            child: BlocConsumer<SyncCubit, SyncState>(
              listenWhen: (prev, curr) => prev.phase != curr.phase,
              listener: _onStateChanged,
              builder: (context, state) {
                return Padding(
                  padding: const EdgeInsets.all(AppLayout.lg),
                  child: _buildPhaseView(context, state),
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  void _onStateChanged(BuildContext context, SyncState state) {
    if (state.phase == SyncPhase.awaitingPinConfirmation &&
        state.pendingConnection != null &&
        !_pinDialogOpen) {
      _openPinDialog(context, state.pendingConnection!);
    } else if (state.phase != SyncPhase.awaitingPinConfirmation &&
        _pinDialogOpen) {
      _pinDialogOpen = false;
      if (Navigator.of(context, rootNavigator: true).canPop()) {
        Navigator.of(context, rootNavigator: true).pop();
      }
    }

    if (state.phase == SyncPhase.completed) {
      final userCubit = context.read<UserCubit>();
      unawaited(userCubit.getAllUsers());
      unawaited(userCubit.rescheduleReminders());
    }
  }

  Widget _buildPhaseView(BuildContext context, SyncState state) {
    return switch (state.phase) {
      SyncPhase.unsupported => SyncStatusCard(
        icon: Icons.phonelink_off_rounded,
        iconColor: AppColors.statusOrange,
        title: context.l10n.nearbySync,
        subtitle: context.l10n.syncUnsupportedPlatform,
      ),
      SyncPhase.idle => SyncModeSelector(
        onAdvertise: () => context.read<SyncCubit>().startAdvertising(),
        onDiscover: () => context.read<SyncCubit>().startDiscovery(),
      ),
      SyncPhase.requestingPermissions => SyncLoadingStatusView(
        title: context.l10n.requestingPermissions,
      ),
      SyncPhase.advertising => SyncWaitingView(
        title: context.l10n.waitingForConnection,
        subtitle: context.l10n.waitForNearbyDeviceDesc,
        onStop: () => context.read<SyncCubit>().stopAndReset(),
      ),
      SyncPhase.discovering => DiscoveredDevicesList(
        endpoints: state.discoveredEndpoints,
        onSelect: (endpoint) =>
            context.read<SyncCubit>().connectToEndpoint(endpoint),
        onStop: () => context.read<SyncCubit>().stopAndReset(),
      ),
      SyncPhase.connecting ||
      SyncPhase.awaitingPinConfirmation => SyncLoadingStatusView(
        title: context.l10n.connectingToDevice(state.targetEndpointName ?? ''),
      ),
      SyncPhase.syncing => SyncProgressView(progress: state.progress),
      SyncPhase.completed => SyncSummaryCard(
        summary:
            state.summary ??
            const SyncSummary(
              added: 0,
              updated: 0,
              deleted: 0,
              unchanged: 0,
              imagesSynced: 0,
            ),
        onDone: () => Navigator.of(context).maybePop(),
      ),
      SyncPhase.error => SyncErrorView(
        message: state.errorKind == SyncErrorKind.permissionDenied
            ? context.l10n.syncPermissionDenied
            : context.l10n.syncFailedMessage(state.errorMessage ?? ''),
        onRetry: () => context.read<SyncCubit>().stopAndReset(),
      ),
    };
  }

  Future<void> _openPinDialog(
    BuildContext context,
    ConnectionInitiatedEvent info,
  ) async {
    _pinDialogOpen = true;
    final syncCubit = context.read<SyncCubit>();
    await showSyncPinDialog(
      context: context,
      info: info,
      onReject: () {
        _pinDialogOpen = false;
        syncCubit.rejectPin();
      },
      onAccept: () {
        _pinDialogOpen = false;
        syncCubit.acceptPin();
      },
    );
    _pinDialogOpen = false;
  }
}
