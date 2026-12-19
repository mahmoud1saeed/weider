import 'package:flutter/material.dart';
import 'package:weider/core/extension/format_number_on_num.dart';
import 'package:weider/core/extension/localization_on_string.dart';
import 'package:weider/core/extension/text_style_on_context.dart';
import 'package:weider/core/extension/with_color_on_text_style.dart';
import 'package:weider/core/theme/app_colors.dart';
import 'package:weider/core/theme/app_layout.dart';

/// Compact full-width KPI banner showing pending receivables across members.
class PendingReceivablesCard extends StatelessWidget {
  const PendingReceivablesCard({
    super.key,
    required this.totalPending,
    required this.pendingCount,
    this.onTap,
  });

  final double totalPending;
  final int pendingCount;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final hasPending = totalPending > 0;
    final accent = hasPending ? AppColors.statusOrange : AppColors.primary;
    final radius = BorderRadius.circular(AppLayout.radiusLg);

    return Material(
      color: AppColors.surfaceBright,
      shape: RoundedRectangleBorder(
        borderRadius: radius,
        side: BorderSide(
          color: hasPending
              ? AppColors.statusOrange.withValues(alpha: 0.45)
              : AppColors.olive,
        ),
      ),
      child: InkWell(
        borderRadius: radius,
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsetsDirectional.symmetric(
            horizontal: AppLayout.lg,
            vertical: AppLayout.md,
          ),
          child: Row(
            spacing: AppLayout.md,
            children: [
              Icon(Icons.payments_outlined, color: accent, size: 22),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      l10n.pendingReceivables,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.semiB14.withColor(
                        AppColors.primaryLighter,
                      ),
                    ),
                    if (pendingCount > 0)
                      Text(
                        l10n.pendingMembersCount(pendingCount),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.reg12.withColor(AppColors.statusOrange),
                      ),
                  ],
                ),
              ),
              Flexible(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: AlignmentDirectional.centerEnd,
                  child: Text(
                    totalPending.roundToDouble().toDecimalPattern(),
                    style: context.semiB20.withColor(accent),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
