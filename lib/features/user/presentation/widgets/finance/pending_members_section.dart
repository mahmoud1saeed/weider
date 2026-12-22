import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:weider/core/extension/localization_on_string.dart';
import 'package:weider/core/extension/text_style_on_context.dart';
import 'package:weider/core/extension/with_color_on_text_style.dart';
import 'package:weider/core/theme/app_colors.dart';
import 'package:weider/core/theme/app_layout.dart';
import 'package:weider/features/user/data/models/user_model/user_model.dart';
import 'package:weider/features/user/presentation/widgets/finance/pending_member_tile.dart';

/// Sliver section listing all member subscriptions with remaining balances.
class PendingMembersSection extends StatelessWidget {
  const PendingMembersSection({
    super.key,
    required this.users,
    required this.amountsHidden,
  });

  final Iterable<UserModel> users;
  final bool amountsHidden;

  List<PendingBalanceEntry> _collectEntries() {
    final entries = <PendingBalanceEntry>[];
    for (final user in users) {
      if (user.isDeleted) continue;
      final subs = user.subscriptions;
      if (subs == null) continue;
      for (var i = 0; i < subs.length; i++) {
        if (subs[i].remainingAmount > 0) {
          entries.add(
            PendingBalanceEntry(
              user: user,
              subscriptionIndex: i,
              subscription: subs[i],
            ),
          );
        }
      }
    }
    entries.sort((a, b) {
      final aDue = a.subscription.paymentDueDate;
      final bDue = b.subscription.paymentDueDate;
      if (aDue != null && bDue != null) {
        final cmp = aDue.compareTo(bDue);
        if (cmp != 0) return cmp;
      } else if (aDue != null) {
        return -1;
      } else if (bDue != null) {
        return 1;
      }
      return b.subscription.remainingAmount.compareTo(
        a.subscription.remainingAmount,
      );
    });
    return entries;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final entries = _collectEntries();

    return SliverMainAxisGroup(
      slivers: [
        SliverToBoxAdapter(
          child: Row(
            children: [
              Expanded(
                child: Text(
                  l10n.pendingBalances,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.semiB20.withColor(AppColors.white),
                ),
              ),
              if (entries.isNotEmpty)
                Container(
                  padding: const EdgeInsetsDirectional.symmetric(
                    horizontal: AppLayout.sm,
                    vertical: AppLayout.xs,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.statusOrange.withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(AppLayout.radiusPill),
                    border: Border.all(
                      color: AppColors.statusOrange.withValues(alpha: 0.45),
                    ),
                  ),
                  child: Text(
                    l10n.pendingMembersCount(entries.length),
                    style: context.med12.withColor(AppColors.statusOrange),
                  ),
                ),
            ],
          ),
        ),
        const SliverGap(AppLayout.md),
        if (entries.isEmpty)
          const SliverToBoxAdapter(child: _PendingEmptyState())
        else
          SliverList.separated(
            itemCount: entries.length,
            separatorBuilder: (_, _) => const Gap(AppLayout.sm),
            itemBuilder: (_, index) => PendingMemberTile(
              entry: entries[index],
              amountsHidden: amountsHidden,
            ),
          ),
        const SliverGap(AppLayout.xl),
      ],
    );
  }
}

class _PendingEmptyState extends StatelessWidget {
  const _PendingEmptyState();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Container(
      padding: const EdgeInsetsDirectional.all(AppLayout.xl),
      decoration: BoxDecoration(
        color: AppColors.surfaceVariant,
        borderRadius: BorderRadius.circular(AppLayout.radiusLg),
        border: Border.all(color: AppColors.neutralBorder),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.check_circle_outline_rounded,
            size: 44,
            color: AppColors.primary,
          ),
          const Gap(AppLayout.md),
          Text(
            l10n.noPendingBalances,
            textAlign: TextAlign.center,
            style: context.semiB18.withColor(AppColors.white),
          ),
          const Gap(AppLayout.xs),
          Text(
            l10n.noPendingBalancesHint,
            textAlign: TextAlign.center,
            style: context.med14.withColor(AppColors.primaryLighter),
          ),
        ],
      ),
    );
  }
}
