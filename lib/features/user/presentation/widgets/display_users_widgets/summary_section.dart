import 'package:flutter/material.dart';
import 'package:weider/core/extension/format_number_on_num.dart';
import 'package:weider/core/extension/text_style_on_context.dart';
import 'package:weider/core/extension/with_color_on_text_style.dart';
import 'package:weider/core/helpers/current_month_name.dart';
import 'package:weider/core/routes.dart';
import 'package:weider/core/theme/app_colors.dart';

import '../../../../../core/extension/localization_on_string.dart';

class SummarySection extends StatelessWidget {
  const SummarySection({
    super.key,
    required this.totalMembers,
    required this.activeMembers,
    required this.expiredMembers,
    required this.monthRevenue,
  });
  final int totalMembers, activeMembers, expiredMembers;
  final double monthRevenue;
  @override
  Widget build(BuildContext context) {
    return SliverGrid(
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 5 / 4,
      ),
      delegate: SliverChildListDelegate([
        _CustomContainer(
          title: context.l10n.totalMembers,
          value: totalMembers,
          valueColor: AppColors.white,
          onTap: () {
            Navigator.pushNamed(context, ScreensName.membersList, arguments: 0);
          },
        ),
        _CustomContainer(
          title: context.l10n.active,
          value: activeMembers,
          valueColor: AppColors.primary,
          onTap: () {
            Navigator.pushNamed(context, ScreensName.membersList, arguments: 1);
          },
        ),
        _CustomContainer(
          title: context.l10n.expiredLabel,
          value: expiredMembers,
          valueColor: AppColors.errorLight,
          info: Row(
            spacing: 5,
            children: [
              Icon(Icons.warning_amber, color: AppColors.errorLight, size: 11),
              Text(
                context.l10n.attentionRequiredSummary,
                style: context.reg12.withColor(AppColors.errorLight),
              ),
            ],
          ),
          onTap: () {
            Navigator.pushNamed(context, ScreensName.membersList, arguments: 2);
          },
        ),
        _CustomContainer(
          title: context.l10n.monthlyRevenue,
          value: monthRevenue.roundToDouble(),
          valueColor: AppColors.white,
          info: Text(
            context.l10n.estimatedFor(currentMonthName(Localizations.localeOf(context))),
            style: context.reg12.withColor(AppColors.primaryLighter),
          ),
        ),
      ]),
    );
  }
}

class _CustomContainer extends StatelessWidget {
  const _CustomContainer({
    required this.title,
    required this.value,
    required this.valueColor,
    this.info,
    this.onTap,
  });
  final String title;
  final num value;
  final Color valueColor;
  final Widget? info;
  final VoidCallback? onTap;
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(16, 16, 16, 16),
      decoration: BoxDecoration(
        border: Border.all(color: AppColors.olive),
        borderRadius: BorderRadius.circular(16),
        color: AppColors.surfaceBright,
      ),
      child: InkWell(
        onTap: onTap,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 4,
          children: [
            Text(
              title,
              style: context.semiB14.withColor(AppColors.primaryLighter),
            ),
            Text(
              value.toDecimalPattern(),
              style: context.extraB40.withColor(valueColor),
            ),
            if (info != null) Expanded(child: info!),
          ],
        ),
      ),
    );
  }
}
