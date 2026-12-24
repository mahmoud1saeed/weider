import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';
import 'package:weider/core/extension/device_info_on_num.dart';
import 'package:weider/core/extension/extension_on_date_time.dart';
import 'package:weider/core/extension/localization_on_string.dart';
import 'package:weider/core/extension/text_style_on_context.dart';
import 'package:weider/core/extension/with_color_on_text_style.dart';
import 'package:weider/core/theme/app_colors.dart';
import 'package:weider/core/theme/app_layout.dart';
import 'package:weider/features/user/data/models/user_model/user_model.dart';
import 'package:weider/features/user/presentation/controllers/user_cubit/user_cubit.dart';
import 'package:weider/features/user/presentation/view/user_info_screen.dart';
import 'package:weider/features/user/presentation/widgets/display_users_widgets/attention_required_section.dart';
import 'package:weider/features/user/presentation/widgets/display_users_widgets/data_list_view.dart';
import 'package:weider/features/user/presentation/widgets/display_users_widgets/search_and_member_list.dart';
import 'package:weider/features/user/presentation/widgets/display_users_widgets/summary_section.dart';

class HomeTabletMasterDetail extends StatelessWidget {
  const HomeTabletMasterDetail({
    super.key,
    required this.searchController,
    required this.statusFilter,
    required this.onFilterChanged,
    required this.onClearFilters,
  });

  final TextEditingController searchController;
  final MemberFilter statusFilter;
  final ValueChanged<MemberFilter> onFilterChanged;
  final VoidCallback onClearFilters;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<UserCubit>();
    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          flex: 42,
          child: Padding(
            padding: EdgeInsets.symmetric(
              vertical: 5.sp(context),
              horizontal: AppLayout.sm,
            ),
            child: CustomScrollView(
              slivers: [
                BlocBuilder<UserCubit, UserState>(
                  buildWhen: (prev, curr) => prev.users != curr.users,
                  builder: (_, state) => SliverMainAxisGroup(
                    slivers: [
                      SummarySection(
                        totalMembers: state.usersCount,
                        activeMembers: state.activeUsers.length,
                        expiredMembers: state.inActiveUsers.length,
                      ),
                      const SliverGap(AppLayout.xl),
                      SliverToBoxAdapter(
                        child: AttentionRequiredSection(
                          activeUsers: state.activeUsers,
                        ),
                      ),
                      const SliverGap(AppLayout.xl),
                    ],
                  ),
                ),
                SearchAndMemberList(
                  searchController: searchController,
                  statusFilter: statusFilter,
                  onFilterChanged: onFilterChanged,
                  onClearFilters: onClearFilters,
                  highlightSelection: true,
                  onUserSelected: cubit.selectUser,
                ),
              ],
            ),
          ),
        ),
        const VerticalDivider(
          width: 1,
          thickness: 1,
          color: AppColors.neutralBorder,
        ),
        const Expanded(flex: 58, child: _MemberDetailPane()),
      ],
    );
  }
}

class _MemberDetailPane extends StatelessWidget {
  const _MemberDetailPane();

  @override
  Widget build(BuildContext context) {
    return BlocSelector<UserCubit, UserState, ({String? id, UserModel? user})>(
      selector: (s) => (
        id: s.selectedUserId,
        user: s.selectedUserId == null ? null : s.users[s.selectedUserId],
      ),
      builder: (context, sel) {
        if (sel.id == null) {
          return const _EmptyDetailPlaceholder(isNotFound: false);
        }
        final user = sel.user;
        if (user == null) {
          return const _EmptyDetailPlaceholder(isNotFound: true);
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _DetailHeader(userModel: user),
            Expanded(
              child: UserInfoBody(
                key: ValueKey(user.id),
                userModel: user,
                padding: const EdgeInsetsDirectional.all(AppLayout.lg),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _DetailHeader extends StatelessWidget {
  const _DetailHeader({required this.userModel});
  final UserModel userModel;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppLayout.lg,
        vertical: AppLayout.sm,
      ),
      decoration: const BoxDecoration(
        color: AppColors.surfaceLow,
        border: Border(bottom: BorderSide(color: AppColors.neutralBorder)),
      ),
      child: Row(
        spacing: AppLayout.sm,
        children: [
          Expanded(
            child: Text(
              userModel.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: context.semiB18.withColor(AppColors.white),
            ),
          ),
          if (userModel.endDate.expireDay > 3)
            EditUserInfoButton(userModel: userModel, replaceRoute: false),
          IconButton(
            tooltip: context.l10n.cancel,
            onPressed: () => context.read<UserCubit>().selectUser(null),
            icon: const Icon(
              Icons.close_rounded,
              color: AppColors.primaryLighter,
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyDetailPlaceholder extends StatelessWidget {
  const _EmptyDetailPlaceholder({required this.isNotFound});
  final bool isNotFound;

  @override
  Widget build(BuildContext context) {
    final isAr = Localizations.localeOf(context).languageCode == 'ar';
    final hint = isNotFound
        ? context.l10n.memberNotFound
        : (isAr
              ? 'اختر عضواً لعرض تفاصيل الاشتراك'
              : 'Select a member to view details');
    return Center(
      child: Padding(
        padding: const EdgeInsetsDirectional.all(AppLayout.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: AppLayout.md,
          children: [
            const Icon(
              Icons.person_search_outlined,
              size: 56,
              color: AppColors.primaryLighter,
            ),
            Text(
              context.l10n.personalDetails,
              textAlign: TextAlign.center,
              style: context.semiB20.withColor(AppColors.white),
            ),
            Text(
              hint,
              textAlign: TextAlign.center,
              style: context.med14.withColor(AppColors.primaryLighter),
            ),
          ],
        ),
      ),
    );
  }
}
