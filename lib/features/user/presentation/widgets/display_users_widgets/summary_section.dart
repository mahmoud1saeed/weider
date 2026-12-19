import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:weider/core/extension/format_number_on_num.dart';
import 'package:weider/core/extension/text_style_on_context.dart';
import 'package:weider/core/extension/with_color_on_text_style.dart';
import 'package:weider/core/helpers/current_month_name.dart';
import 'package:weider/core/routes.dart';
import 'package:weider/core/theme/app_colors.dart';
import 'package:weider/core/theme/app_layout.dart';
import 'package:weider/features/user/presentation/widgets/display_users_widgets/pending_receivables_card.dart';

import '../../../../../core/extension/localization_on_string.dart';

class SummarySection extends StatelessWidget {
  const SummarySection({
    super.key,
    required this.totalMembers,
    required this.activeMembers,
    required this.expiredMembers,
    required this.monthRevenue,
    this.pendingReceivables = 0,
    this.pendingCount = 0,
    this.onPendingTap,
  });
  final int totalMembers, activeMembers, expiredMembers;
  final double monthRevenue;
  final double pendingReceivables;
  final int pendingCount;
  final VoidCallback? onPendingTap;
  @override
  Widget build(BuildContext context) {
    final textScale = MediaQuery.textScalerOf(context).scale(1.0);
    final grid = SliverLayoutBuilder(
      builder: (context, constraints) {
        final isExpanded = AppLayout.isWidthExpanded(
          constraints.crossAxisExtent,
        );
        final crossAxisCount = isExpanded ? 4 : 2;
        final aspectRatio = textScale > 1.15 ? 1.05 : 1.25;

        return SliverGrid(
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: crossAxisCount,
            crossAxisSpacing: AppLayout.md,
            mainAxisSpacing: AppLayout.md,
            childAspectRatio: aspectRatio,
          ),
          delegate: SliverChildListDelegate([
            _CustomContainer(
              title: context.l10n.totalMembers,
              value: totalMembers,
              valueColor: AppColors.white,
              onTap: () {
                Navigator.pushNamed(
                  context,
                  ScreensName.membersList,
                  arguments: 0,
                );
              },
            ),
            _CustomContainer(
              title: context.l10n.active,
              value: activeMembers,
              valueColor: AppColors.primary,
              onTap: () {
                Navigator.pushNamed(
                  context,
                  ScreensName.membersList,
                  arguments: 1,
                );
              },
            ),
            _CustomContainer(
              title: context.l10n.expiredLabel,
              value: expiredMembers,
              valueColor: AppColors.errorLight,
              info: Row(
                spacing: 5,
                children: [
                  const Icon(
                    Icons.warning_amber,
                    color: AppColors.errorLight,
                    size: 12,
                  ),
                  Flexible(
                    child: Text(
                      context.l10n.attentionRequiredSummary,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.reg12.withColor(AppColors.errorLight),
                    ),
                  ),
                ],
              ),
              onTap: () {
                Navigator.pushNamed(
                  context,
                  ScreensName.membersList,
                  arguments: 2,
                );
              },
            ),
            _CustomContainer(
              title: context.l10n.monthlyRevenue,
              value: monthRevenue.roundToDouble(),
              valueColor: AppColors.white,
              info: Text(
                context.l10n.estimatedFor(
                  currentMonthName(Localizations.localeOf(context)),
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: context.reg12.withColor(AppColors.primaryLighter),
              ),
            ),
          ]),
        );
      },
    );

    return SliverMainAxisGroup(
      slivers: [
        grid,
        const SliverGap(AppLayout.md),
        SliverToBoxAdapter(
          child: PendingReceivablesCard(
            totalPending: pendingReceivables,
            pendingCount: pendingCount,
            onTap: onPendingTap,
          ),
        ),
      ],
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
    final radius = BorderRadius.circular(AppLayout.radiusLg);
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
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: AppLayout.xs,
            children: [
              Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: context.semiB14.withColor(AppColors.primaryLighter),
              ),
              Expanded(
                child: Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: AlignmentDirectional.centerStart,
                    child: Text(
                      value.toDecimalPattern(),
                      style: context.extraB40.withColor(valueColor),
                    ),
                  ),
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
