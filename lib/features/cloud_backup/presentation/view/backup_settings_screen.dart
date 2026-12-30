import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:weider/core/theme/app_colors.dart';
import 'package:weider/core/theme/app_layout.dart';
import 'package:weider/core/utils/custom_snack_bar.dart';
import 'package:weider/features/cloud_backup/domain/entities/backup_snapshot.dart';
import 'package:weider/features/cloud_backup/presentation/controllers/backup_cubit.dart';
import 'package:weider/features/cloud_backup/presentation/controllers/backup_progress_formatter.dart';
import 'package:weider/features/cloud_backup/presentation/controllers/backup_state.dart';
import 'package:weider/features/cloud_backup/presentation/widgets/backup_account_card.dart';
import 'package:weider/features/cloud_backup/presentation/widgets/backup_action_card.dart';
import 'package:weider/features/cloud_backup/presentation/widgets/backup_dialogs.dart';
import 'package:weider/features/cloud_backup/presentation/widgets/backup_options_card.dart';
import 'package:weider/features/cloud_backup/presentation/widgets/backup_progress_panel.dart';
import 'package:weider/features/cloud_backup/presentation/widgets/backup_snapshots_section.dart';
import 'package:weider/features/cloud_backup/presentation/widgets/compress_images_tile.dart';
import 'package:weider/features/notifications/presentation/controllers/notification_center_cubit.dart';
import 'package:weider/features/user/presentation/controllers/user_cubit/user_cubit.dart';

class BackupSettingsScreen extends StatelessWidget {
  const BackupSettingsScreen({super.key});

  Future<void> _handleBackupTap(BuildContext context, BackupState state) async {
    final cubit = context.read<BackupCubit>();
    if (cubit.shouldWarnBeforeBackup()) {
      final confirmed = await BackupDialogs.confirmSuspiciousBackup(
        context,
        currentCount: state.data.currentMemberCount,
        previousCount: state.data.preferences.lastBackedUpMemberCount,
      );
      if (!confirmed || !context.mounted) return;
    }
    unawaited(cubit.backupNow());
  }

  Future<void> _handleRestoreTap(
    BuildContext context,
    BackupSnapshot snapshot,
  ) async {
    final confirmed = await BackupDialogs.confirmRestore(context);
    if (!confirmed || !context.mounted) return;
    unawaited(context.read<BackupCubit>().restoreSnapshot(snapshot));
  }

  void _reloadActiveCubits(BuildContext context) {
    try {
      unawaited(context.read<UserCubit>().getAllUsers());
    } catch (_) {
      // UserCubit may not be mounted in isolated routes/tests.
    }
    try {
      context.read<NotificationCenterCubit>().loadNotifications();
    } catch (_) {
      // NotificationCenterCubit may not be mounted above this route.
    }
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('النسخ الاحتياطي السحابي'),
          actions: [
            BlocBuilder<BackupCubit, BackupState>(
              buildWhen: (prev, curr) =>
                  prev.isRefreshing != curr.isRefreshing ||
                  prev.isBusy != curr.isBusy,
              builder: (context, state) {
                if (state.isRefreshing && !state.isBusy) {
                  return const Padding(
                    padding: EdgeInsets.all(AppLayout.md),
                    child: SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: AppColors.primary,
                      ),
                    ),
                  );
                }
                return IconButton(
                  tooltip: 'تحديث النسخ',
                  onPressed: state.isBusy
                      ? null
                      : () => context.read<BackupCubit>().refreshSnapshots(),
                  icon: const Icon(
                    Icons.refresh_rounded,
                    color: AppColors.white,
                  ),
                );
              },
            ),
          ],
        ),
        body: BlocConsumer<BackupCubit, BackupState>(
          listener: (context, state) {
            if (state is BackupSuccess) {
              if (state.didRestore) {
                _reloadActiveCubits(context);
              }
              showCustomSnackBar(
                context,
                state.message,
                status: SnackBarStatus.success,
              );
            } else if (state is BackupError) {
              showCustomSnackBar(
                context,
                state.message,
                status: SnackBarStatus.failure,
              );
            }
          },
          builder: (context, state) {
            final data = state.data;
            final snapshots = data.snapshots;
            final restoringId = state is BackupRestoring
                ? state.snapshotId
                : null;

            return ListView(
              padding: const EdgeInsets.all(AppLayout.lg),
              children: [
                if (state is BackupLoading)
                  const LinearProgressIndicator(color: AppColors.primary),
                if (state is BackupLoading)
                  const SizedBox(height: AppLayout.md),
                BackupAccountCard(
                  email: data.accountEmail,
                  isBusy: state.isBusy,
                  onSignIn: () => context.read<BackupCubit>().signIn(),
                  onSignOut: () => context.read<BackupCubit>().signOut(),
                ),
                const SizedBox(height: AppLayout.md),
                BackupOptionsCard(
                  autoBackupEnabled: data.preferences.autoBackupEnabled,
                  includeImages: data.preferences.includeImages,
                  onAutoBackupChanged: (v) =>
                      context.read<BackupCubit>().setAutoBackup(v),
                  onIncludeImagesChanged: (v) =>
                      context.read<BackupCubit>().setIncludeImages(v),
                ),
                const SizedBox(height: AppLayout.md),
                CompressImagesTile(
                  enabled: !state.isBusy,
                  activeImageNamesProvider: () =>
                      context.read<BackupCubit>().collectActiveImageNames(),
                ),
                const SizedBox(height: AppLayout.md),
                BackupActionCard(
                  isSignedIn: data.isSignedIn,
                  isBackingUp: state is BackupBackingUp,
                  isBusy: state.isBusy,
                  lastBackupAt: data.effectiveLastBackupAt,
                  lastBackupSizeBytes: data.cachedLastBackupSizeBytes,
                  statusLabel: state is BackupBackingUp
                      ? state.statusMessage
                      : null,
                  progress: state is BackupBackingUp ? state.progress : null,
                  currentMemberCount: data.currentMemberCount,
                  onBackupPressed: () => _handleBackupTap(context, state),
                ),
                const SizedBox(height: AppLayout.xl),
                if (state is BackupRestoring) ...[
                  BackupProgressPanel(
                    statusLabel:
                        state.statusMessage ??
                        BackupProgressFormatter.restoringData,
                    progress: state.progress,
                  ),
                  const SizedBox(height: AppLayout.md),
                ],
                BackupSnapshotsSection(
                  isSignedIn: data.isSignedIn,
                  isRefreshing: state.isRefreshing,
                  isBusy: state.isBusy,
                  snapshots: snapshots,
                  cachedLastBackupTime: data.cachedLastBackupTime,
                  cachedLastBackupSizeBytes: data.cachedLastBackupSizeBytes,
                  restoringId: restoringId,
                  onRestore: (snapshot) => _handleRestoreTap(context, snapshot),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
