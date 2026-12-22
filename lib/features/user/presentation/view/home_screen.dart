import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:weider/core/extension/locale_on_context.dart';
import 'package:weider/core/extension/localization_on_string.dart';
import 'package:weider/core/utils/custom_snack_bar.dart';
import 'package:weider/features/user/presentation/widgets/add_new_member_button.dart';
import 'package:weider/features/user/presentation/widgets/switch_language_button.dart';

import '../../../../core/constants/language_enum.dart';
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
          leadingWidth: 126,

          leading: Padding(
            padding: EdgeInsets.only(
              left: context.langCode == AppLanguage.ar ? 16 : 0,
              right: context.langCode == AppLanguage.en ? 16 : 0,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,

              children: [
                // IconButton(
                //   onPressed: () {
                //     Navigator.pushNamed(context, ScreensName.meInfo);
                //   },
                //   icon: Icon(Icons.info_outline),
                // ),
                ExportIconButton(),
                ImportIconButton(),
              ],
            ),
          ),
          titleSpacing: 0,

          ///*(text)
          title:
              // IconButton(
              //   onPressed: () async {
              //     // await AppUserAuthDataSource.signInWithGoogle();
              //   },
              //   icon: Icon(Icons.login),
              // ),
              Text(
                context.l10n.commandCenter,
                style: context.semiB18.copyWith(color: AppColors.white),
              ),
          actionsPadding: EdgeInsets.only(left: 10),
          actions: [
            Padding(
              padding: EdgeInsets.only(
                left: context.langCode == AppLanguage.ar ? 16 : 0,
                right: context.langCode == AppLanguage.en ? 16 : 0,
              ),
              child: SwitchLanguageButton(),
            ),

            // Image.asset(
            //   "assets/images/wing.png",
            //   width: 40,
            //   height: 40,
            //   cacheHeight: 40,
            //   cacheWidth: 40,
            // ),
          ],

          // shape: RoundedRectangleBorder(
          //   borderRadius: BorderRadiusGeometry.circular(16),
          // ),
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
            child: HomeScreenBody(),
          ),
        ),

        floatingActionButton: AddNewMemberButton(),
      ),
    );
  }
}
