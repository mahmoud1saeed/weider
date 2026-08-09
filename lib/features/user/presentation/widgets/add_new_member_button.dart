import 'package:flutter/material.dart';
import 'package:weider/core/routes.dart';
import 'package:weider/core/theme/app_colors.dart';

class AddNewMemberButton extends StatelessWidget {
  const AddNewMemberButton({super.key});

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
