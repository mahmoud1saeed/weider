import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:weider/core/theme/app_colors.dart';
import 'package:weider/core/theme/app_layout.dart';
import 'package:weider/core/utils/custom_snack_bar.dart';
import 'package:weider/features/cloud_backup/domain/entities/backup_snapshot.dart';
import 'package:weider/features/cloud_backup/presentation/controllers/backup_cubit.dart';
import 'package:weider/features/cloud_backup/presentation/controllers/backup_state.dart';
import 'package:weider/features/cloud_backup/presentation/widgets/backup_account_card.dart';
import 'package:weider/features/cloud_backup/presentation/widgets/backup_action_card.dart';
import 'package:weider/features/cloud_backup/presentation/widgets/backup_dialogs.dart';
import 'package:weider/features/cloud_backup/presentation/widgets/backup_options_card.dart';
import 'package:weider/features/cloud_backup/presentation/widgets/backup_snapshot_tile.dart';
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
            IconButton(
              tooltip: 'تحديث النسخ',
              onPressed: () => context.read<BackupCubit>().refreshSnapshots(),
              icon: const Icon(Icons.refresh_rounded, color: AppColors.white),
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
                  lastBackupAt: data.preferences.lastBackupAt,
                  currentMemberCount: data.currentMemberCount,
                  onBackupPressed: () => _handleBackupTap(context, state),
                ),
                const SizedBox(height: AppLayout.xl),
                const Text(
                  'النسخة الاحتياطية على Google Drive',
                  style: TextStyle(
                    color: AppColors.white,
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: AppLayout.sm),
                if (!data.isSignedIn)
                  const Text(
                    'سجّل الدخول لعرض النسخ الاحتياطية المحفوظة.',
                    style: TextStyle(color: AppColors.gray),
                  )
                else if (snapshots.isEmpty)
                  const Text(
                    'لا توجد نسخ احتياطية محفوظة بعد.',
                    style: TextStyle(color: AppColors.gray),
                  )
                else
                  for (final snapshot in snapshots) ...[
                    BackupSnapshotTile(
                      snapshot: snapshot,
                      isRestoring: restoringId == snapshot.id,
                      isBusy: state.isBusy,
                      onRestore: () => _handleRestoreTap(context, snapshot),
                    ),
                    const SizedBox(height: AppLayout.sm),
                  ],
              ],
            );
          },
        ),
      ),
    );
  }
}
