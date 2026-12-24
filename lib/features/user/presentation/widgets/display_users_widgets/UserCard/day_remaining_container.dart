import 'package:flutter/material.dart';
import 'package:weider/core/extension/text_style_on_context.dart';
import 'package:weider/core/theme/app_layout.dart';

import '../../../../../../core/theme/app_colors.dart';

class DayRemaingingContainer extends StatelessWidget {
  const DayRemaingingContainer({
    super.key,
    required this.title,
    this.isSoon = false,
    this.compact = false,
  });
  final String title;
  final bool isSoon;
  final bool compact;
  @override
  Widget build(BuildContext context) {
    final tint = isSoon ? AppColors.errorLight : AppColors.primary;
    final bg = isSoon
        ? AppColors.errorLight.withValues(alpha: 0.18)
        : AppColors.primaryOpacity20;
    return Container(
      padding: EdgeInsetsDirectional.symmetric(
        vertical: compact ? 3 : 6,
        horizontal: compact ? AppLayout.sm : AppLayout.md,
      ),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppLayout.radiusPill),
        border: Border.all(color: tint.withValues(alpha: 0.45), width: 0.8),
        color: bg,
      ),
      child: Text(
        title,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: (compact ? context.med12 : context.semiB14).copyWith(
          color: tint,
        ),
      ),
    );
  }
}
