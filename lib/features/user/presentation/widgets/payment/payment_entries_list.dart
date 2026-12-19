import 'package:flutter/material.dart';
import 'package:weider/core/extension/extension_on_date_time.dart';
import 'package:weider/core/extension/localization_on_string.dart';
import 'package:weider/core/extension/text_style_on_context.dart';
import 'package:weider/core/extension/with_color_on_text_style.dart';
import 'package:weider/core/theme/app_colors.dart';
import 'package:weider/core/theme/app_layout.dart';
import 'package:weider/features/user/data/models/payment_entry/payment_entry.dart';
import 'package:weider/features/user/presentation/widgets/payment/payment_status_badge.dart';

/// Compact list of past installment entries for a subscription.
class PaymentEntriesList extends StatelessWidget {
  const PaymentEntriesList({
    super.key,
    required this.entries,
    this.paymentDueDate,
  });

  final List<PaymentEntry> entries;
  final DateTime? paymentDueDate;

  @override
  Widget build(BuildContext context) {
    if (entries.isEmpty && paymentDueDate == null) {
      return const SizedBox.shrink();
    }

    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: AppLayout.xs,
      children: [
        if (paymentDueDate != null)
          Text(
            l10n.dueDateLabel(paymentDueDate!.toLocal().toFullYearMonthDay),
            style: context.reg12.withColor(AppColors.statusOrange),
          ),
        if (entries.isNotEmpty) ...[
          Text(
            l10n.paymentHistory,
            style: context.reg12.withColor(AppColors.primaryLighter),
          ),
          for (final entry in entries)
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              spacing: AppLayout.sm,
              children: [
                Flexible(
                  child: Text(
                    entry.note != null && entry.note!.isNotEmpty
                        ? '${entry.paidAt.toLocal().toFullYearMonthDay} • ${entry.note}'
                        : entry.paidAt.toLocal().toFullYearMonthDay,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.reg12.withColor(AppColors.lightGray),
                  ),
                ),
                Text(
                  PaymentStatusBadge.formatAmount(entry.amount),
                  style: context.med12.withColor(AppColors.primary),
                ),
              ],
            ),
        ],
      ],
    );
  }
}
