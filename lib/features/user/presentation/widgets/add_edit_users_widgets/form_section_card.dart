import 'package:flutter/material.dart';
import 'package:weider/core/extension/text_style_on_context.dart';
import 'package:weider/core/extension/with_color_on_text_style.dart';
import 'package:weider/core/theme/app_colors.dart';
import 'package:weider/core/theme/app_layout.dart';

class FormSectionCard extends StatelessWidget {
  const FormSectionCard({
    super.key,
    required this.title,
    required this.children,
    this.spacing = AppLayout.xl,
  });

  final String title;
  final List<Widget> children;
  final double spacing;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppLayout.radiusMd),
        color: AppColors.surfaceVariant,
      ),
      padding: const EdgeInsetsDirectional.all(AppLayout.xl),
      child: Column(
        spacing: spacing,
        children: [
          Row(
            spacing: AppLayout.md,
            children: [
              Container(width: 4, height: 25, color: AppColors.primary),
              Expanded(
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.semiB20.withColor(AppColors.white),
                ),
              ),
            ],
          ),
          ...children,
        ],
      ),
    );
  }
}
