import 'package:flutter/material.dart';
import 'package:weider/core/extension/format_number_on_num.dart';
import 'package:weider/core/extension/text_style_on_context.dart';
import 'package:weider/core/extension/with_color_on_text_style.dart';
import 'package:weider/core/theme/app_colors.dart';
import 'package:weider/core/theme/app_layout.dart';

/// Responsive KPI card for non-financial member counts on the Home screen.
class MemberCountCard extends StatelessWidget {
  const MemberCountCard({
    super.key,
    required this.title,
    required this.value,
    required this.valueColor,
    this.info,
    this.horizontal = false,
    this.onTap,
  });

  final String title;
  final num value;
  final Color valueColor;
  final Widget? info;
  final bool horizontal;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(AppLayout.radiusLg);
    final label = Text(
      title,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: context.semiB14.withColor(AppColors.primaryLighter),
    );
    final count = FittedBox(
      fit: BoxFit.scaleDown,
      alignment: horizontal
          ? AlignmentDirectional.centerEnd
          : AlignmentDirectional.centerStart,
      child: Text(
        value.toDecimalPattern(),
        style: context.extraB40.withColor(valueColor),
      ),
    );

    return Material(
      color: AppColors.surfaceBright,
      shape: RoundedRectangleBorder(
        borderRadius: radius,
        side: const BorderSide(color: AppColors.olive),
      ),
      child: InkWell(
        borderRadius: radius,
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsetsDirectional.all(AppLayout.lg),
          child: horizontal
              ? Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  spacing: AppLayout.md,
                  children: [
                    Flexible(
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        spacing: AppLayout.sm,
                        children: [
                          const Icon(
                            Icons.groups_outlined,
                            color: AppColors.primaryLighter,
                            size: 22,
                          ),
                          Flexible(child: label),
                        ],
                      ),
                    ),
                    Flexible(child: count),
                  ],
                )
              : Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: AppLayout.xs,
                  children: [
                    label,
                    Expanded(
                      child: Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: count,
                      ),
                    ),
                    if (info != null) info!,
                  ],
                ),
        ),
      ),
    );
  }
}
