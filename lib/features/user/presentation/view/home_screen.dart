import 'package:flutter/material.dart';
import 'package:weider/core/extension/localization_on_string.dart';
import 'package:weider/core/routes.dart';
import 'package:weider/core/theme/app_colors.dart';

import '../../../export_file/presentation/widgets/export_icon_button.dart';
import '../../../export_file/presentation/widgets/import_icon_button.dart';

import '../widgets/display_users_widgets/display_users_body.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          onPressed: () {
            Navigator.pushNamed(context, ScreensName.meInfo);
          },
          icon: Icon(Icons.info_outline),
        ),

        ///*(text)
        title: Text(
          context.l10n.commandCenter,
          // style: context.semiB18.copyWith(color: AppColors.onPrimary),
        ),
        actionsPadding: EdgeInsets.only(left: 10),
        actions: [
          ExportIconButton(),
          ImportIconButton(),
          Image.asset(
            "assets/images/wing.png",
            width: 10,
            height: 10,
            cacheHeight: 10,
            cacheWidth: 10,
          ),
        ],

        // shape: RoundedRectangleBorder(
        //   borderRadius: BorderRadiusGeometry.circular(16),
        // ),
      ),
      body: HomeScreenBody(),

      floatingActionButton: _AddNewMemberButton(),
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
          Navigator.pushNamed(context, ScreensName.addEditUser);
        },
      ),
    );
  }
}
