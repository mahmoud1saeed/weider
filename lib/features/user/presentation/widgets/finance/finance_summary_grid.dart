import 'package:flutter/material.dart';
import 'package:weider/core/extension/format_number_on_num.dart';
import 'package:weider/core/extension/localization_on_string.dart';
import 'package:weider/core/extension/text_style_on_context.dart';
import 'package:weider/core/extension/with_color_on_text_style.dart';
import 'package:weider/core/helpers/current_month_name.dart';
import 'package:weider/core/theme/app_colors.dart';
import 'package:weider/core/theme/app_layout.dart';
import 'package:weider/features/user/domain/services/payment_totals.dart';

const String kMaskedAmount = '••••';

/// Responsive KPI grid displaying monthly income, collected, pending, and credit.
class FinanceSummaryGrid extends StatelessWidget {
  const FinanceSummaryGrid({
    super.key,
    required this.monthRevenue,
    required this.paymentTotals,
    required this.amountsHidden,
  });

  final double monthRevenue;
  final PaymentTotals paymentTotals;
  final bool amountsHidden;

  String _formatValue(double value) =>
      amountsHidden ? kMaskedAmount : value.roundToDouble().toDecimalPattern();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final textScale = MediaQuery.textScalerOf(context).scale(1.0);
    final pendingCount = paymentTotals.partialCount + paymentTotals.unpaidCount;
    final hasPending = paymentTotals.totalPending > 0;
    final hasAdvance = paymentTotals.totalAdvance > 0;
    final monthName = currentMonthName(Localizations.localeOf(context));

    return SliverLayoutBuilder(
      builder: (context, constraints) {
        final isExpanded = AppLayout.isExpandedWidth(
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
            _FinanceKpiCard(
              title: l10n.monthlyRevenue,
              valueText: _formatValue(monthRevenue),
              valueColor: AppColors.primary,
              subtitle: l10n.estimatedFor(monthName),
              subtitleColor: AppColors.primaryLighter,
            ),
            _FinanceKpiCard(
              title: l10n.totalCollected,
              valueText: _formatValue(paymentTotals.totalCollected),
              valueColor: AppColors.white,
            ),
            _FinanceKpiCard(
              title: l10n.pendingReceivables,
              valueText: _formatValue(paymentTotals.totalPending),
              valueColor: hasPending
                  ? AppColors.statusOrange
                  : AppColors.primary,
              borderColor: hasPending
                  ? AppColors.statusOrange.withValues(alpha: 0.45)
                  : AppColors.olive,
              subtitle: pendingCount > 0
                  ? l10n.pendingMembersCount(pendingCount)
                  : null,
              subtitleColor: AppColors.statusOrange,
            ),
            _FinanceKpiCard(
              title: l10n.advanceCredit,
              valueText: _formatValue(paymentTotals.totalAdvance),
              valueColor: hasAdvance
                  ? AppColors.statusBlue
                  : AppColors.primaryLighter,
              borderColor: hasAdvance
                  ? AppColors.statusBlue.withValues(alpha: 0.45)
                  : AppColors.olive,
            ),
          ]),
        );
      },
    );
  }
}

class _FinanceKpiCard extends StatelessWidget {
  const _FinanceKpiCard({
    required this.title,
    required this.valueText,
    required this.valueColor,
    this.borderColor = AppColors.olive,
    this.subtitle,
    this.subtitleColor = AppColors.primaryLighter,
  });

  final String title;
  final String valueText;
  final Color valueColor;
  final Color borderColor;
  final String? subtitle;
  final Color subtitleColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsetsDirectional.all(AppLayout.lg),
      decoration: BoxDecoration(
        color: AppColors.surfaceBright,
        borderRadius: BorderRadius.circular(AppLayout.radiusLg),
        border: Border.all(color: borderColor),
      ),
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
                  valueText,
                  style: context.b32.withColor(valueColor),
                ),
              ),
            ),
          ),
          if (subtitle != null)
            Text(
              subtitle!,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: context.reg12.withColor(subtitleColor),
            ),
        ],
      ),
    );
  }
}
