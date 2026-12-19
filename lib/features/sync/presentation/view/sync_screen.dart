import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';
import 'package:weider/core/extension/localization_on_string.dart';
import 'package:weider/core/extension/text_style_on_context.dart';
import 'package:weider/core/extension/with_color_on_text_style.dart';
import 'package:weider/core/theme/app_colors.dart';
import 'package:weider/core/theme/app_layout.dart';
import 'package:weider/features/sync/data/sync_coordinator.dart';
import 'package:weider/features/sync/domain/repositories/nearby_transport.dart';
import 'package:weider/features/sync/presentation/controllers/sync_cubit/sync_cubit.dart';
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
              listener: (context, state) {
                if (state.phase == SyncPhase.awaitingPinConfirmation &&
                    state.pendingConnection != null &&
                    !_pinDialogOpen) {
                  _showPinDialog(context, state.pendingConnection!);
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
              },
              builder: (context, state) {
                return Padding(
                  padding: const EdgeInsets.all(AppLayout.lg),
                  child: switch (state.phase) {
                    SyncPhase.unsupported => _StatusCard(
                      icon: Icons.phonelink_off_rounded,
                      iconColor: AppColors.statusOrange,
                      title: context.l10n.nearbySync,
                      subtitle: context.l10n.syncUnsupportedPlatform,
                    ),
                    SyncPhase.idle => _IdleChoiceView(
                      onAdvertise: () =>
                          context.read<SyncCubit>().startAdvertising(),
                      onDiscover: () =>
                          context.read<SyncCubit>().startDiscovery(),
                    ),
                    SyncPhase.requestingPermissions => _LoadingStatusView(
                      title: context.l10n.requestingPermissions,
                    ),
                    SyncPhase.advertising => _WaitingView(
                      title: context.l10n.waitingForConnection,
                      subtitle: context.l10n.waitForNearbyDeviceDesc,
                      onStop: () => context.read<SyncCubit>().stopAndReset(),
                    ),
                    SyncPhase.discovering => _DiscoveryView(
                      endpoints: state.discoveredEndpoints,
                      onSelect: (endpoint) =>
                          context.read<SyncCubit>().connectToEndpoint(endpoint),
                      onStop: () => context.read<SyncCubit>().stopAndReset(),
                    ),
                    SyncPhase.connecting ||
                    SyncPhase.awaitingPinConfirmation => _LoadingStatusView(
                      title: context.l10n.connectingToDevice(
                        state.targetEndpointName ?? '',
                      ),
                    ),
                    SyncPhase.syncing => _SyncProgressView(
                      progress: state.progress,
                    ),
                    SyncPhase.completed => _CompletedSummaryView(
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
                    SyncPhase.error => _ErrorView(
                      message: state.errorKind == SyncErrorKind.permissionDenied
                          ? context.l10n.syncPermissionDenied
                          : context.l10n.syncFailedMessage(
                              state.errorMessage ?? '',
                            ),
                      onRetry: () => context.read<SyncCubit>().stopAndReset(),
                    ),
                  },
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _showPinDialog(
    BuildContext context,
    ConnectionInitiatedEvent info,
  ) async {
    _pinDialogOpen = true;
    final syncCubit = context.read<SyncCubit>();
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: AppColors.surfaceLow,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppLayout.radiusLg),
            side: const BorderSide(color: AppColors.neutralBorder),
          ),
          title: Text(
            context.l10n.verifyConnectionPin,
            style: context.semiB18.withColor(AppColors.white),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                context.l10n.verifyConnectionPinDesc(info.endpointName),
                style: context.med14.withColor(AppColors.primaryLighter),
              ),
              const Gap(AppLayout.lg),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppLayout.xl,
                  vertical: AppLayout.md,
                ),
                decoration: BoxDecoration(
                  color: AppColors.surfaceVariant,
                  borderRadius: BorderRadius.circular(AppLayout.radiusMd),
                  border: Border.all(color: AppColors.primary),
                ),
                child: Text(
                  info.authenticationDigits,
                  style: context.b32.withColor(AppColors.primary),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                _pinDialogOpen = false;
                Navigator.of(dialogContext).pop();
                syncCubit.rejectPin();
              },
              child: Text(
                context.l10n.reject,
                style: context.semiB14.withColor(AppColors.errorLight),
              ),
            ),
            ElevatedButton(
              onPressed: () {
                _pinDialogOpen = false;
                Navigator.of(dialogContext).pop();
                syncCubit.acceptPin();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: AppColors.primaryDark,
              ),
              child: Text(
                context.l10n.accept,
                style: context.semiB14.withColor(AppColors.primaryDark),
              ),
            ),
          ],
        );
      },
    );
    _pinDialogOpen = false;
  }
}

class _IdleChoiceView extends StatelessWidget {
  final VoidCallback onAdvertise;
  final VoidCallback onDiscover;

  const _IdleChoiceView({required this.onAdvertise, required this.onDiscover});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          context.l10n.nearbySyncSubtitle,
          style: context.med14.withColor(AppColors.primaryLighter),
        ),
        const Gap(AppLayout.xl),
        _SyncOptionCard(
          icon: Icons.wifi_tethering_rounded,
          title: context.l10n.waitForNearbyDevice,
          subtitle: context.l10n.waitForNearbyDeviceDesc,
          onTap: onAdvertise,
        ),
        const Gap(AppLayout.md),
        _SyncOptionCard(
          icon: Icons.radar_rounded,
          title: context.l10n.searchForNearbyDevice,
          subtitle: context.l10n.searchForNearbyDeviceDesc,
          onTap: onDiscover,
        ),
      ],
    );
  }
}

class _SyncOptionCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _SyncOptionCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surfaceLow,
      borderRadius: BorderRadius.circular(AppLayout.radiusLg),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppLayout.radiusLg),
        child: Container(
          padding: const EdgeInsets.all(AppLayout.lg),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppLayout.radiusLg),
            border: Border.all(color: AppColors.neutralBorder),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(AppLayout.md),
                decoration: BoxDecoration(
                  color: AppColors.primaryOpacity10,
                  borderRadius: BorderRadius.circular(AppLayout.radiusMd),
                ),
                child: Icon(icon, color: AppColors.primary, size: 28),
              ),
              const Gap(AppLayout.lg),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: context.semiB16.withColor(AppColors.white),
                    ),
                    const Gap(AppLayout.xs),
                    Text(
                      subtitle,
                      style: context.reg12.withColor(AppColors.primaryLighter),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.chevron_right_rounded,
                color: AppColors.primaryLighter,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _WaitingView extends StatelessWidget {
  final String title;
  final String subtitle;
  final VoidCallback onStop;

  const _WaitingView({
    required this.title,
    required this.subtitle,
    required this.onStop,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Center(
          child: CircularProgressIndicator(color: AppColors.primary),
        ),
        const Gap(AppLayout.xl),
        Text(
          title,
          textAlign: TextAlign.center,
          style: context.semiB18.withColor(AppColors.white),
        ),
        const Gap(AppLayout.sm),
        Text(
          subtitle,
          textAlign: TextAlign.center,
          style: context.med14.withColor(AppColors.primaryLighter),
        ),
        const Gap(AppLayout.xl),
        OutlinedButton(
          onPressed: onStop,
          style: OutlinedButton.styleFrom(
            foregroundColor: AppColors.white,
            side: const BorderSide(color: AppColors.neutralBorder),
            padding: const EdgeInsets.symmetric(vertical: AppLayout.md),
          ),
          child: Text(context.l10n.stopWaiting),
        ),
      ],
    );
  }
}

class _DiscoveryView extends StatelessWidget {
  final List<DiscoveredEndpoint> endpoints;
  final ValueChanged<DiscoveredEndpoint> onSelect;
  final VoidCallback onStop;

  const _DiscoveryView({
    required this.endpoints,
    required this.onSelect,
    required this.onStop,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            const SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: AppColors.primary,
              ),
            ),
            const Gap(AppLayout.md),
            Expanded(
              child: Text(
                context.l10n.searchingNearbyDevices,
                style: context.semiB16.withColor(AppColors.white),
              ),
            ),
            TextButton(
              onPressed: onStop,
              child: Text(
                context.l10n.stopWaiting,
                style: context.semiB14.withColor(AppColors.primaryLighter),
              ),
            ),
          ],
        ),
        const Gap(AppLayout.lg),
        Text(
          context.l10n.discoveredDevices,
          style: context.semiB14.withColor(AppColors.primaryLighter),
        ),
        const Gap(AppLayout.sm),
        Expanded(
          child: endpoints.isEmpty
              ? Center(
                  child: Text(
                    context.l10n.noDevicesFoundYet,
                    textAlign: TextAlign.center,
                    style: context.med14.withColor(AppColors.gray),
                  ),
                )
              : ListView.separated(
                  itemCount: endpoints.length,
                  separatorBuilder: (_, _) => const Gap(AppLayout.sm),
                  itemBuilder: (context, index) {
                    final endpoint = endpoints[index];
                    return ListTile(
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppLayout.radiusMd),
                        side: const BorderSide(color: AppColors.neutralBorder),
                      ),
                      tileColor: AppColors.surfaceLow,
                      leading: const Icon(
                        Icons.phone_android_rounded,
                        color: AppColors.primary,
                      ),
                      title: Text(
                        endpoint.endpointName,
                        style: context.semiB16.withColor(AppColors.white),
                      ),
                      trailing: const Icon(
                        Icons.link_rounded,
                        color: AppColors.primary,
                      ),
                      onTap: () => onSelect(endpoint),
                    );
                  },
                ),
        ),
      ],
    );
  }
}

class _LoadingStatusView extends StatelessWidget {
  final String title;

  const _LoadingStatusView({required this.title});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const CircularProgressIndicator(color: AppColors.primary),
        const Gap(AppLayout.lg),
        Text(
          title,
          textAlign: TextAlign.center,
          style: context.semiB16.withColor(AppColors.white),
        ),
      ],
    );
  }
}

class _SyncProgressView extends StatelessWidget {
  final SyncProgress? progress;

  const _SyncProgressView({required this.progress});

  @override
  Widget build(BuildContext context) {
    final stepText = switch (progress?.step) {
      SyncCoordinatorStep.sendingManifest => context.l10n.syncStepSendingData,
      SyncCoordinatorStep.mergingRecords => context.l10n.syncStepMerging,
      SyncCoordinatorStep.transferringImages =>
        context.l10n.syncStepTransferringImages(
          progress?.imagesReceived ?? 0,
          progress?.imagesExpected ?? 0,
        ),
      SyncCoordinatorStep.completing => context.l10n.syncStepCompleting,
      null => context.l10n.syncingData,
    };

    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const CircularProgressIndicator(color: AppColors.primary),
        const Gap(AppLayout.lg),
        Text(
          context.l10n.syncingData,
          style: context.semiB18.withColor(AppColors.white),
        ),
        const Gap(AppLayout.sm),
        Text(
          stepText,
          textAlign: TextAlign.center,
          style: context.med14.withColor(AppColors.primaryLighter),
        ),
      ],
    );
  }
}

class _CompletedSummaryView extends StatelessWidget {
  final SyncSummary summary;
  final VoidCallback onDone;

  const _CompletedSummaryView({required this.summary, required this.onDone});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.all(AppLayout.lg),
          decoration: BoxDecoration(
            color: AppColors.surfaceLow,
            borderRadius: BorderRadius.circular(AppLayout.radiusLg),
            border: Border.all(color: AppColors.neutralBorder),
          ),
          child: Column(
            children: [
              const Icon(
                Icons.check_circle_rounded,
                color: AppColors.primary,
                size: 56,
              ),
              const Gap(AppLayout.md),
              Text(
                context.l10n.syncCompletedTitle,
                style: context.semiB20.withColor(AppColors.white),
              ),
              const Gap(AppLayout.lg),
              Wrap(
                spacing: AppLayout.md,
                runSpacing: AppLayout.md,
                alignment: WrapAlignment.center,
                children: [
                  _SummaryChip(
                    label: context.l10n.syncAddedCount,
                    value: summary.added,
                    color: AppColors.primary,
                  ),
                  _SummaryChip(
                    label: context.l10n.syncUpdatedCount,
                    value: summary.updated,
                    color: AppColors.statusBlue,
                  ),
                  _SummaryChip(
                    label: context.l10n.syncDeletedCount,
                    value: summary.deleted,
                    color: AppColors.statusOrange,
                  ),
                  _SummaryChip(
                    label: context.l10n.syncImagesCount,
                    value: summary.imagesSynced,
                    color: AppColors.primaryLighter,
                  ),
                ],
              ),
            ],
          ),
        ),
        const Gap(AppLayout.xl),
        ElevatedButton(
          onPressed: onDone,
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primary,
            foregroundColor: AppColors.primaryDark,
            padding: const EdgeInsets.symmetric(vertical: AppLayout.md),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppLayout.radiusMd),
            ),
          ),
          child: Text(
            context.l10n.syncDone,
            style: context.semiB16.withColor(AppColors.primaryDark),
          ),
        ),
      ],
    );
  }
}

class _SummaryChip extends StatelessWidget {
  final String label;
  final int value;
  final Color color;

  const _SummaryChip({
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 112,
      padding: const EdgeInsets.symmetric(
        horizontal: AppLayout.md,
        vertical: AppLayout.sm,
      ),
      decoration: BoxDecoration(
        color: AppColors.surfaceVariant,
        borderRadius: BorderRadius.circular(AppLayout.radiusMd),
        border: Border.all(color: AppColors.neutralBorder),
      ),
      child: Column(
        children: [
          Text('$value', style: context.semiB20.withColor(color)),
          const Gap(AppLayout.xs),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: context.reg12.withColor(AppColors.primaryLighter),
          ),
        ],
      ),
    );
  }
}

class _ErrorView extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _ErrorView({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _StatusCard(
          icon: Icons.error_outline_rounded,
          iconColor: AppColors.errorLight,
          title: context.l10n.nearbySync,
          subtitle: message,
        ),
        const Gap(AppLayout.xl),
        ElevatedButton(
          onPressed: onRetry,
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primary,
            foregroundColor: AppColors.primaryDark,
            padding: const EdgeInsets.symmetric(vertical: AppLayout.md),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppLayout.radiusMd),
            ),
          ),
          child: Text(
            context.l10n.syncRetry,
            style: context.semiB16.withColor(AppColors.primaryDark),
          ),
        ),
      ],
    );
  }
}

class _StatusCard extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String title;
  final String subtitle;

  const _StatusCard({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppLayout.lg),
      decoration: BoxDecoration(
        color: AppColors.surfaceLow,
        borderRadius: BorderRadius.circular(AppLayout.radiusLg),
        border: Border.all(color: AppColors.neutralBorder),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: iconColor, size: 48),
          const Gap(AppLayout.md),
          Text(title, style: context.semiB18.withColor(AppColors.white)),
          const Gap(AppLayout.sm),
          Text(
            subtitle,
            textAlign: TextAlign.center,
            style: context.med14.withColor(AppColors.primaryLighter),
          ),
        ],
      ),
    );
  }
}
