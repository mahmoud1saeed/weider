import 'package:flutter/material.dart';

import '../extension/text_style_on_context.dart';
import '../extension/with_color_on_text_style.dart';
import '../theme/app_colors.dart';

enum SnackBarStatus { success, failure, info }

showCustomSnackBar(
  BuildContext context,
  String message, {
  SnackBarStatus status = SnackBarStatus.failure,
}) {
  ScaffoldMessenger.of(context)
    ..clearSnackBars()
    ..showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        duration: Duration(seconds: 2),
        backgroundColor: switch (status) {
          SnackBarStatus.info => AppColors.primary,
          SnackBarStatus.success => AppColors.statusBlue,
          SnackBarStatus.failure => AppColors.statusOrange,
        },
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadiusGeometry.circular(16),
        ),
        margin: EdgeInsets.all(16),
        content: Text(
          message,
          style: context.semiB16.withColor(AppColors.surface),
        ),
      ),
    );
}
