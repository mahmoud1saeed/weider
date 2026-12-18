import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';
import 'package:weider/core/extension/device_info_on_num.dart';
import 'package:weider/core/extension/localization_on_string.dart';
import 'package:weider/core/extension/text_style_on_context.dart';
import 'package:weider/core/extension/with_color_on_text_style.dart';
import 'package:weider/core/theme/app_colors.dart';
import 'package:weider/core/theme/app_layout.dart';
import 'package:weider/core/utils/custom_snack_bar.dart';
import 'package:weider/features/user/presentation/controllers/user_cubit/user_cubit.dart';
import 'package:weider/features/user/presentation/widgets/user_cubit_listener.dart';

import '../../../../../main.dart';
import '../../../../sharing_file/presentation/controllers/import_file/import_file_cubit.dart';
import '../../../../sharing_file/presentation/widgets/dialogs/import_progress_dialog.dart';
import 'attention_required_section.dart';
import 'data_list_view.dart';
import 'summary_section.dart';
import 'search_bar.dart' as sb;

class HomeScreenBody extends StatefulWidget {
  const HomeScreenBody({super.key});

  @override
  State<HomeScreenBody> createState() => _DisplayUsersBodyState();
}

class _DisplayUsersBodyState extends State<HomeScreenBody> with RouteAware {
  // int _total;
  // int _filteredNumber;
  bool _isImportDialogOpen = false;
  MemberFilter _statusFilter = MemberFilter.all;
  late TextEditingController _searchController;
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final ModalRoute? modalRoute = ModalRoute.of(context);
    if (modalRoute is PageRoute) {
      routeObserver.subscribe(this, modalRoute);
    }
  }

  @override
  void didPopNext() {
    context.read<UserCubit>().getAllUsers();
    super.didPopNext();
  }

  @override
  void initState() {
    super.initState();
    context.read<UserCubit>().getAllUsers();
    _searchController = TextEditingController();
  }

  @override
  void dispose() {
    routeObserver.unsubscribe(this);
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<ImportFileCubit, ImportFileState>(
      listener: (context, state) {
        if (state is ImportFileLoading && !_isImportDialogOpen) {
          _isImportDialogOpen = true;

          showDialog(
            context: context,
            barrierDismissible: false,
            useRootNavigator: true,
            builder: (_) => BlocProvider.value(
              value: context.read<ImportFileCubit>(),
              child: const ImportProgressDialog(),
            ),
          );
        }

        if (state is ImportFileCancelled) {
          showCustomSnackBar(
            context,
            context.l10n.importedCancel,
            status: SnackBarStatus.info,
          );
        }

        if (state is ImportFileSuccess || state is ImportFileFailed) {
          if (state is ImportFileSuccess) {
            context.read<UserCubit>().getAllUsers();
          }
          switch (state) {
            case ImportFileSuccess _:
              {
                showCustomSnackBar(
                  context,
                  context.l10n.importedSuccessfully,
                  status: SnackBarStatus.success,
                );
                break;
              }
            case ImportFileFailed _:
              {
                showCustomSnackBar(
                  context,
                  context.l10n.importedFailed,

                  status: SnackBarStatus.failure,
                );
                break;
              }
            default:
              break;
          }
          if (_isImportDialogOpen) {
            _isImportDialogOpen = false;

            Navigator.of(context, rootNavigator: true).pop();
          }
        }
      },
      child: GestureDetector(
        onTap: () {
          FocusScope.of(context).unfocus();
        },
        child: Padding(
          padding: EdgeInsets.symmetric(
            vertical: 5.sp(context),
            horizontal: 5.sp(context),
          ),
          child: CustomScrollView(
            slivers: [
              BlocConsumer<UserCubit, UserState>(
                listenWhen: (previous, current) =>
                    previous.actions != current.actions,
                listener: UserCubitListener.listen,
                buildWhen: (previous, current) =>
                    previous.users != current.users,
                builder: (context, state) {
                  return SliverMainAxisGroup(
                    slivers: [
                      SummarySection(
                        totalMembers: state.usersCount,
                        activeMembers: state.activeUsers.length,
                        expiredMembers: state.inActiveUsers.length,
                        monthRevenue: state.totalMonthPrice,
                      ),
                      const SliverGap(24),
                      SliverToBoxAdapter(
                        child: AttentionRequiredSection(
                          activeUsers: state.activeUsers,
                        ),
                      ),
                      const SliverGap(24),
                    ],
                  );
                },
              ),

              _SearchAndMemberList(
                searchController: _searchController,
                statusFilter: _statusFilter,
                onFilterChanged: (filter) {
                  setState(() {
                    _statusFilter = filter;
                  });
                },
                onClearFilters: () {
                  _searchController.clear();
                  setState(() {
                    _statusFilter = MemberFilter.all;
                  });
                  context.read<UserCubit>().filterUsers(userName: '');
                },
              ),
            ],
          ),
        ),
      ),
    );

    // return Container(
    //   margin: EdgeInsets.symmetric(horizontal: 10, vertical: 5),
    //   child: UserCard(
    //     userModel: UserModel.mock()

    //   ),
    // );
  }
}

class _SearchAndMemberList extends StatelessWidget {
  const _SearchAndMemberList({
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
