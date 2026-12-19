import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:weider/core/extension/localization_on_string.dart';
import 'package:weider/core/routes.dart';
import 'package:weider/core/theme/app_layout.dart';
import 'package:weider/core/utils/custom_snack_bar.dart';
import 'package:weider/features/notifications/presentation/widgets/notification_bell_button.dart';
import 'package:weider/features/user/presentation/widgets/add_new_member_button.dart';
import 'package:weider/features/user/presentation/widgets/switch_language_button.dart';

import '../../../../core/dependency_injection/di.dart';
import '../../../../core/extension/text_style_on_context.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../sharing_file/presentation/controllers/export_file/export_file_cubit.dart';
import '../../../sharing_file/presentation/widgets/export_icon_button.dart';
import '../../../sharing_file/presentation/widgets/import_icon_button.dart';
import '../controllers/user_cubit/user_cubit.dart';
import '../widgets/display_users_widgets/display_users_body.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<ExportFileCubit>(
          create: (context) => sl<ExportFileCubit>(),
        ),
      ],
      child: Scaffold(
        appBar: AppBar(
          leadingWidth: 112,
          leading: const Padding(
            padding: EdgeInsetsDirectional.only(start: AppLayout.sm),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [ExportIconButton(), ImportIconButton()],
            ),
          ),
          titleSpacing: 0,
          title: Text(
            context.l10n.commandCenter,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: context.semiB18.copyWith(color: AppColors.white),
          ),
          actionsPadding: const EdgeInsetsDirectional.only(end: AppLayout.sm),
          actions: [
            IconButton(
              tooltip: context.l10n.finance,
              onPressed: () =>
                  Navigator.of(context).pushNamed(ScreensName.finance),
              icon: const Icon(
                Icons.account_balance_wallet_outlined,
                color: AppColors.white,
              ),
            ),
            IconButton(
              tooltip: context.l10n.nearbySync,
              onPressed: () =>
                  Navigator.of(context).pushNamed(ScreensName.sync),
              icon: const Icon(Icons.sync_rounded, color: AppColors.white),
            ),
            const NotificationBellButton(),
            const Padding(
              padding: EdgeInsetsDirectional.only(end: AppLayout.sm),
              child: SwitchLanguageButton(),
            ),
          ],
        ),
        body: RefreshIndicator(
          onRefresh: () async {
            context.read<UserCubit>().getAllUsers();
          },
          child: MultiBlocListener(
            listeners: [
              BlocListener<ExportFileCubit, ExportFileState>(
                listener: (context, state) {
                  if (state is ExportFileSuccess) {
                    showCustomSnackBar(
                      context,
                      context.l10n.exportedSuccessfully,
                      status: SnackBarStatus.success,
                    );
                  }
                  if (state is ExportFileCancelled) {
                    showCustomSnackBar(
                      context,
                      context.l10n.exportedCancel,
                      status: SnackBarStatus.info,
                    );
                  }
                },
              ),
            ],
            child: const HomeScreenBody(),
          ),
        ),

        floatingActionButton: const AddNewMemberButton(),
      ),
    );
  }
}
