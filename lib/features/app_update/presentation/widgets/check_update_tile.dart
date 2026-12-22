import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:weider/core/dependency_injection/di.dart';
import 'package:weider/core/theme/app_colors.dart';
import 'package:weider/core/theme/app_layout.dart';
import 'package:weider/core/utils/custom_snack_bar.dart';
import 'package:weider/features/app_update/presentation/controllers/update_cubit.dart';
import 'package:weider/features/app_update/presentation/controllers/update_state.dart';
import 'package:weider/features/app_update/presentation/widgets/update_dialog.dart';

class CheckUpdateTile extends StatelessWidget {
  const CheckUpdateTile({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<UpdateCubit>(
      create: (_) => sl<UpdateCubit>(),
      child: const _CheckUpdateTileBody(),
    );
  }
}

class _CheckUpdateTileBody extends StatefulWidget {
  const _CheckUpdateTileBody();

  @override
  State<_CheckUpdateTileBody> createState() => _CheckUpdateTileBodyState();
}

class _CheckUpdateTileBodyState extends State<_CheckUpdateTileBody> {
  late final Future<String> _versionFuture;

  @override
  void initState() {
    super.initState();
    _versionFuture = context.read<UpdateCubit>().getCurrentVersion();
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<UpdateCubit, UpdateState>(
      listenWhen: (previous, current) =>
          (previous is! UpdateAvailable && current is UpdateAvailable) ||
          current is UpdateUpToDate ||
          (current is UpdateError && current.info == null),
      listener: (context, state) {
        if (state is UpdateAvailable) {
          UpdateDialog.show(
            context,
            state.info,
            cubit: context.read<UpdateCubit>(),
          );
        } else if (state is UpdateUpToDate) {
          showCustomSnackBar(
            context,
            'أنت تستخدم أحدث إصدار بالفعل (v${state.currentVersion})',
            status: SnackBarStatus.success,
          );
        } else if (state is UpdateError) {
          showCustomSnackBar(
            context,
            state.message,
            status: SnackBarStatus.failure,
          );
        }
      },
      builder: (context, state) {
        final isChecking = state is UpdateChecking;

        return Material(
          color: AppColors.surfaceLow,
          borderRadius: BorderRadius.circular(AppLayout.radiusMd),
          child: ListTile(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppLayout.radiusMd),
              side: const BorderSide(color: AppColors.neutralBorder),
            ),
            leading: const Icon(
              Icons.system_update_rounded,
              color: AppColors.primary,
            ),
            title: const Text(
              'التحقق من التحديثات',
              style: TextStyle(color: AppColors.white),
            ),
            subtitle: FutureBuilder<String>(
              future: _versionFuture,
              builder: (context, snapshot) {
                final version = snapshot.data;
                return Text(
                  version != null
                      ? 'الإصدار الحالي: v$version'
                      : 'جارٍ القراءة...',
                  style: const TextStyle(color: AppColors.lightGray),
                );
              },
            ),
            trailing: isChecking
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: AppColors.primary,
                    ),
                  )
                : const Icon(
                    Icons.chevron_left_rounded,
                    color: AppColors.lightGray,
                  ),
            onTap: isChecking
                ? null
                : () => context.read<UpdateCubit>().checkForUpdate(),
          ),
        );
      },
    );
  }
}
