import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:weider/core/extension/locale_on_context.dart';
import 'package:weider/core/extension/localization_on_string.dart';
import 'package:weider/core/extension/text_style_on_context.dart';
import 'package:weider/core/extension/with_color_on_text_style.dart';
import 'package:weider/core/routes.dart';
import 'package:weider/core/theme/app_colors.dart';
import 'package:weider/core/utils/custom_snack_bar.dart';
import 'package:weider/core/utils/locale_cubit.dart';
import 'package:weider/features/export_file/presentation/controllers/export_file/export_file_cubit.dart';

import '../../../../core/constants/language_enum.dart';
import '../../../../core/dependency_injection/di.dart';
import '../../../export_file/presentation/widgets/export_icon_button.dart';
import '../../../export_file/presentation/widgets/import_icon_button.dart';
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
          title: Text(
            context.l10n.commandCenter,
            // style: context.semiB18.copyWith(color: AppColors.onPrimary),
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
        body: BlocListener<ExportFileCubit, ExportFileState>(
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
          child: HomeScreenBody(),
        ),

        floatingActionButton: _AddNewMemberButton(),
      ),
    );
  }
}

class SwitchLanguageButton extends StatelessWidget {
  const SwitchLanguageButton({super.key});

  @override
  Widget build(BuildContext context) {
    final locale = context.watch<LocaleCubit>().state;

    return SegmentedButton<AppLanguage>(
      style: ButtonStyle(
        padding: WidgetStateProperty.all(const EdgeInsets.all(0)),
        visualDensity: VisualDensity.compact,
        shape: WidgetStatePropertyAll(
          RoundedRectangleBorder(borderRadius: BorderRadiusGeometry.circular(8)),
        ),
        backgroundColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return AppColors.primary;
          }
          return Colors.transparent;
        }),
      ),
      multiSelectionEnabled: false,
      selected: {
        locale.languageCode == AppLanguage.ar.name
            ? AppLanguage.ar
            : AppLanguage.en,
      },
      showSelectedIcon: false,
      segments: [
        ButtonSegment(
          value: AppLanguage.en,
          label: Text(
            'EN',
            style: context.med12.withColor(
              locale.languageCode == AppLanguage.ar.name
                  ? AppColors.white
                  : AppColors.surface,
            ),
          ),
        ),
        ButtonSegment(
          value: AppLanguage.ar,
          label: Text(
            'AR',
            style: context.med12.withColor(
              locale.languageCode == AppLanguage.ar.name
                  ? AppColors.surface
                  : AppColors.white,
            ),
          ),
        ),
      ],
      onSelectionChanged: (value) {
        context.read<LocaleCubit>().changeLanguage(value.first);
      },
    );
  }
}

class _AddNewMemberButton extends StatelessWidget {
  const _AddNewMemberButton();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0, right: 8),
      child: IconButton(
        style: ButtonStyle(
          shadowColor: WidgetStatePropertyAll(AppColors.primary),
          elevation: WidgetStatePropertyAll(6),
          padding: WidgetStatePropertyAll(EdgeInsets.all(4)),
          backgroundColor: WidgetStatePropertyAll(AppColors.primary),
        ),
        icon: Icon(Icons.add, size: 48),
        onPressed: () {
          Navigator.pushNamed(context, ScreensName.putUser);
        },
      ),
    );
  }
}
