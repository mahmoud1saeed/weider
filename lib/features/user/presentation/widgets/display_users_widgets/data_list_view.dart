import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';
import 'package:weider/core/extension/localization_on_string.dart';
import 'package:weider/core/extension/text_style_on_context.dart';
import 'package:weider/core/extension/with_color_on_text_style.dart';
import 'package:weider/core/theme/app_colors.dart';
import 'package:weider/core/theme/app_layout.dart';
import 'package:weider/features/user/data/models/user_model/user_model.dart';
import 'package:weider/features/user/domain/services/payment_mode.dart';
import 'package:weider/features/user/presentation/controllers/user_cubit/user_cubit.dart';

import 'user_card_list.dart';

enum MemberFilter { all, active, inactive, pending }

class DataListView extends StatelessWidget {
  const DataListView({
    super.key,
    this.statusFilter = MemberFilter.all,
    this.hasSearchQuery = false,
    this.onClearFilters,
    this.highlightSelection = false,
    this.onUserSelected,
  });

  final MemberFilter statusFilter;
  final bool hasSearchQuery;
  final VoidCallback? onClearFilters;
  final bool highlightSelection;
  final ValueChanged<String>? onUserSelected;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<UserCubit, UserState>(
      buildWhen: (previous, current) =>
          previous.users != current.users ||
          previous.filteredUser != current.filteredUser,
      builder: (context, state) {
        final baseUsers =
            state.filteredUser ?? state.users.values.toList(growable: false);
        final users = switch (statusFilter) {
          MemberFilter.all => baseUsers,
          MemberFilter.active =>
            baseUsers.where((u) => u.isActive).toList(growable: false),
          MemberFilter.inactive =>
            baseUsers.where((u) => !u.isActive).toList(growable: false),
          MemberFilter.pending =>
            baseUsers
                .where((u) => PaymentModeHelper.totalRemainingForUser(u) > 0)
                .toList(growable: false),
        };

        if (users.isEmpty) {
          final isFiltered = hasSearchQuery || statusFilter != MemberFilter.all;
          return SliverToBoxAdapter(
            child: _EmptyMembersState(
              isFiltered: isFiltered && state.users.isNotEmpty,
              onClearFilters: onClearFilters,
            ),
          );
        }

        return UserCardList(
          users: users,
          highlightSelection: highlightSelection,
          onUserSelected: onUserSelected,
        );
      },
    );
  }
}

class _EmptyMembersState extends StatelessWidget {
  const _EmptyMembersState({required this.isFiltered, this.onClearFilters});

  final bool isFiltered;
  final VoidCallback? onClearFilters;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: AppLayout.lg),
      padding: const EdgeInsetsDirectional.all(AppLayout.xl),
      decoration: BoxDecoration(
        color: AppColors.surfaceVariant,
        borderRadius: BorderRadius.circular(AppLayout.radiusLg),
        border: Border.all(color: AppColors.neutralBorder),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            isFiltered ? Icons.search_off_rounded : Icons.group_off_outlined,
            size: 44,
            color: AppColors.primaryLighter,
          ),
          const Gap(AppLayout.md),
          Text(
            isFiltered
                ? context.l10n.noMatchingMembers
                : context.l10n.noMembersYet,
            textAlign: TextAlign.center,
            style: context.semiB18.withColor(AppColors.white),
          ),
          if (!isFiltered) ...[
            const Gap(AppLayout.xs),
            Text(
              context.l10n.noMembersHint,
              textAlign: TextAlign.center,
              style: context.med14.withColor(AppColors.primaryLighter),
            ),
          ],
          if (isFiltered && onClearFilters != null) ...[
            const Gap(AppLayout.lg),
            OutlinedButton.icon(
              onPressed: onClearFilters,
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.primary,
                side: const BorderSide(color: AppColors.olive),
              ),
              icon: const Icon(Icons.filter_alt_off_outlined, size: 18),
              label: Text(context.l10n.clearFilters),
            ),
          ],
        ],
      ),
    );
  }
}
