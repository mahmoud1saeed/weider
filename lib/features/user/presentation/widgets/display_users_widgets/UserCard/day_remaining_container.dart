import 'package:flutter/material.dart';
import 'package:weider/core/extension/text_style_on_context.dart';

import '../../../../../../core/theme/app_colors.dart';

class DayRemaingingContainer extends StatelessWidget {
  const DayRemaingingContainer({
    super.key,
    required this.title,
    this.isSoon = false,
  });
  final String title;
  final bool isSoon;
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(vertical: 4, horizontal: 10),
      decoration: BoxDecoration(
        borderRadius: BorderRadiusDirectional.only(
          bottomStart: Radius.circular(16),
        ),

        color: isSoon ? AppColors.errorLight : AppColors.primaryOpacity20,
      ),
      child: Text(
        title,
        style: context.semiB14.copyWith(
          color: isSoon ? AppColors.expireColor : AppColors.primary,
        ),
      ),
    );
  }
}
