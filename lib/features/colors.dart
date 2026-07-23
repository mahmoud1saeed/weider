import 'package:flutter/material.dart';
import 'package:weider/core/extension/text_style_on_context.dart';
import 'package:weider/core/extension/with_color_on_text_style.dart';
import 'package:weider/core/theme/app_colors.dart';

class MyColorPage extends StatelessWidget {
  const MyColorPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(),
      body: GridView(
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
        ),
        children: [
          Container(
            height: 100,
            color: AppColors.olive,
            child: Text(
              "olive",
              style: context.med14.withColor(AppColors.white),
            ),
          ),
          Container(
            height: 100,
            color: AppColors.oliveOpacity30,
            child: Text(
              "oliveOpacity30",
              style: context.med14.withColor(AppColors.white),
            ),
          ),
          Container(
            height: 100,
            color: AppColors.oliveOpacity50,
            child: Text(
              "oliveOpacity50",
              style: context.med14.withColor(AppColors.white),
            ),
          ),
          Container(
            height: 100,
            color: AppColors.gray,
            child: Text("gray", style: context.med14.withColor(AppColors.white)),
          ),
          Container(
            height: 100,
            color: AppColors.neutralBorder,
            child: Text(
              "neutralBorder",
              style: context.med14.withColor(AppColors.white),
            ),
          ),
          Container(
            height: 100,
            color: AppColors.surface,
            child: Text(
              "surface",
              style: context.med14.withColor(AppColors.white),
            ),
          ),
          Container(
            height: 100,
            color: AppColors.surfaceBright,
            child: Text(
              "surfaceBright",
              style: context.med14.withColor(AppColors.white),
            ),
          ),
          Container(
            height: 100,
            color: AppColors.surfaceLow,
            child: Text(
              "surfaceLow",
              style: context.med14.withColor(AppColors.white),
            ),
          ),
          Container(
            height: 100,
            color: AppColors.surfaceLowest,
            child: Text(
              "surfaceLowest",
              style: context.med14.withColor(AppColors.white),
            ),
          ),
          Container(
            height: 100,
            color: AppColors.surfaceVariant,
            child: Text(
              "surfaceVariant",
              style: context.med14.withColor(AppColors.white),
            ),
          ),
          Container(
            height: 100,
            color: AppColors.surfaceBrightOpacity50,
            child: Text(
              "surfaceBrightOpacity50",
              style: context.med14.withColor(AppColors.white),
            ),
          ),
          Container(
            height: 100,
            color: AppColors.primaryDark,
            child: Text(
              "primaryDark",
              style: context.med14.withColor(AppColors.white),
            ),
          ),
          Container(
            height: 100,
            color: AppColors.surfaceOpacity80,
            child: Text(
              "surfaceOpacity80",
              style: context.med14.withColor(AppColors.white),
            ),
          ),
        ],
      ),
    );
  }
}
