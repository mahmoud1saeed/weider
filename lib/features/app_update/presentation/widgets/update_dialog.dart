import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:weider/core/theme/app_colors.dart';
import 'package:weider/core/theme/app_layout.dart';
import 'package:weider/features/app_update/domain/entities/update_info.dart';
import 'package:weider/features/app_update/presentation/controllers/update_cubit.dart';
import 'package:weider/features/app_update/presentation/controllers/update_state.dart';
import 'package:weider/features/app_update/presentation/widgets/update_dialog_status.dart';

class UpdateDialog extends StatelessWidget {
  const UpdateDialog({super.key, required this.info});

  final UpdateInfo info;

  static Future<void> show(
    BuildContext context,
    UpdateInfo info, {
    required UpdateCubit cubit,
  }) {
    return showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => BlocProvider<UpdateCubit>.value(
        value: cubit,
        child: UpdateDialog(info: info),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: BlocConsumer<UpdateCubit, UpdateState>(
        listenWhen: (previous, current) =>
            (previous is UpdateInstalling || previous is UpdateDownloading) &&
            current is UpdateIdle,
        listener: (context, _) {
          if (Navigator.of(context).canPop()) {
            Navigator.of(context).pop();
          }
        },
        builder: (context, state) {
          final isDownloading = state is UpdateDownloading;
          final isInstalling = state is UpdateInstalling;
          final isBusy = isDownloading || isInstalling;
          final progress = isDownloading ? state.progress : 0.0;
          final errorMessage = state is UpdateError ? state.message : null;
          final notes = info.releaseNotes.isNotEmpty
              ? info.releaseNotes
              : 'تحسينات عامة وإصلاحات للأخطاء.';

          return PopScope(
            canPop: !isBusy,
            child: AlertDialog(
              backgroundColor: AppColors.surfaceLow,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppLayout.radiusLg),
                side: const BorderSide(color: AppColors.neutralBorder),
              ),
              title: Row(
                children: [
                  const Icon(
                    Icons.system_update_rounded,
                    color: AppColors.primary,
                  ),
                  const SizedBox(width: AppLayout.sm),
                  const Expanded(
                    child: Text(
                      'تحديث جديد متاح',
                      style: TextStyle(color: AppColors.white, fontSize: 18),
                    ),
                  ),
                  UpdateVersionBadge(version: info.version),
                ],
              ),
              content: SizedBox(
                width: double.maxFinite,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxHeight: 220),
                      child: SingleChildScrollView(
                        child: Text(
                          notes,
                          style: const TextStyle(
                            color: AppColors.lightGray,
                            height: 1.5,
                          ),
                        ),
                      ),
                    ),
                    UpdateStatusSection(
                      isDownloading: isDownloading,
                      isInstalling: isInstalling,
                      progress: progress,
                      errorMessage: errorMessage,
                    ),
                  ],
                ),
              ),
              actionsOverflowButtonSpacing: AppLayout.xs,
              actions: isBusy
                  ? null
                  : [
                      TextButton(
                        onPressed: () {
                          context.read<UpdateCubit>().skipVersion(info.version);
                          Navigator.of(context).pop();
                        },
                        child: const Text(
                          'تجاهل هذا الإصدار',
                          style: TextStyle(color: AppColors.gray),
                        ),
                      ),
                      TextButton(
                        onPressed: () {
                          context.read<UpdateCubit>().dismiss();
                          Navigator.of(context).pop();
                        },
                        child: const Text(
                          'لاحقاً',
                          style: TextStyle(color: AppColors.lightGray),
                        ),
                      ),
                      FilledButton(
                        style: FilledButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          foregroundColor: AppColors.primaryDark,
                        ),
                        onPressed: () => context
                            .read<UpdateCubit>()
                            .downloadAndInstall(info),
                        child: const Text('تحديث الآن'),
                      ),
                    ],
            ),
          );
        },
      ),
    );
  }
}
