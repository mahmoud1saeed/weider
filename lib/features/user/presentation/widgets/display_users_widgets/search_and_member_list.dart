import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:weider/core/extension/localization_on_string.dart';
import 'package:weider/core/extension/text_style_on_context.dart';
import 'package:weider/core/extension/with_color_on_text_style.dart';
import 'package:weider/core/theme/app_colors.dart';
import 'package:weider/core/theme/app_layout.dart';
import 'package:weider/features/user/presentation/widgets/display_users_widgets/data_list_view.dart';
import 'package:weider/features/user/presentation/widgets/display_users_widgets/search_bar.dart'
    as sb;

class SearchAndMemberList extends StatelessWidget {
  const SearchAndMemberList({
    super.key,
    required this.searchController,
    required this.statusFilter,
    required this.onFilterChanged,
    required this.onClearFilters,
    this.highlightSelection = false,
    this.onUserSelected,
  });

  final TextEditingController searchController;
  final MemberFilter statusFilter;
  final ValueChanged<MemberFilter> onFilterChanged;
  final VoidCallback onClearFilters;
  final bool highlightSelection;
  final ValueChanged<String>? onUserSelected;

  @override
  Widget build(BuildContext context) {
    return SliverMainAxisGroup(
      slivers: [
        SliverToBoxAdapter(
          child: Text(
            context.l10n.allMembers,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: context.semiB20.withColor(AppColors.white),
          ),
        ),
        const SliverGap(AppLayout.sm),
        SliverToBoxAdapter(child: sb.SearchBar(controller: searchController)),
        const SliverGap(AppLayout.md),
        SliverToBoxAdapter(
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              spacing: AppLayout.sm,
              children: [
                _StatusFilterChip(
                  label: context.l10n.all,
                  selected: statusFilter == MemberFilter.all,
                  onSelected: () => onFilterChanged(MemberFilter.all),
                ),
                _StatusFilterChip(
                  label: context.l10n.activeStatus,
                  selected: statusFilter == MemberFilter.active,
                  onSelected: () => onFilterChanged(MemberFilter.active),
                ),
                _StatusFilterChip(
                  label: context.l10n.inactiveStatus,
                  selected: statusFilter == MemberFilter.inactive,
                  onSelected: () => onFilterChanged(MemberFilter.inactive),
                ),
                _StatusFilterChip(
                  label: context.l10n.pendingPaymentFilter,
                  selected: statusFilter == MemberFilter.pending,
                  onSelected: () => onFilterChanged(MemberFilter.pending),
                ),
              ],
            ),
          ),
        ),
        const SliverGap(AppLayout.lg),
        ValueListenableBuilder<TextEditingValue>(
          valueListenable: searchController,
          builder: (context, searchValue, _) {
            return DataListView(
              statusFilter: statusFilter,
              hasSearchQuery: searchValue.text.trim().isNotEmpty,
              onClearFilters: onClearFilters,
              highlightSelection: highlightSelection,
              onUserSelected: onUserSelected,
            );
          },
        ),
        const SliverGap(AppLayout.xl),
      ],
    );
  }
}

class _StatusFilterChip extends StatelessWidget {
  const _StatusFilterChip({
    required this.label,
    required this.selected,
    required this.onSelected,
  });

  final String label;
  final bool selected;
  final VoidCallback onSelected;

  @override
  Widget build(BuildContext context) {
    return FilterChip(
      label: Text(
        label,
        style: context.med14.withColor(
          selected ? AppColors.primaryDark : AppColors.lightGray,
        ),
      ),
      selected: selected,
      showCheckmark: false,
      backgroundColor: AppColors.surfaceVariant,
      selectedColor: AppColors.primary,
      side: BorderSide(
        color: selected ? AppColors.primary : AppColors.neutralBorder,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppLayout.radiusPill),
      ),
      onSelected: (_) => onSelected(),
    );
  }
}
