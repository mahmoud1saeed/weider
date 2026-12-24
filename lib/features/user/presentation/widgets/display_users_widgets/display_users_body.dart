import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';
import 'package:weider/core/extension/device_info_on_num.dart';
import 'package:weider/core/theme/app_layout.dart';
import 'package:weider/features/user/presentation/controllers/user_cubit/user_cubit.dart';
import 'package:weider/features/user/presentation/widgets/display_users_widgets/attention_required_section.dart';
import 'package:weider/features/user/presentation/widgets/display_users_widgets/data_list_view.dart';
import 'package:weider/features/user/presentation/widgets/display_users_widgets/home_tablet_master_detail.dart';
import 'package:weider/features/user/presentation/widgets/display_users_widgets/import_file_listener.dart';
import 'package:weider/features/user/presentation/widgets/display_users_widgets/search_and_member_list.dart';
import 'package:weider/features/user/presentation/widgets/display_users_widgets/summary_section.dart';
import 'package:weider/features/user/presentation/widgets/user_cubit_listener.dart';
import 'package:weider/main.dart';

class HomeScreenBody extends StatefulWidget {
  const HomeScreenBody({super.key});

  @override
  State<HomeScreenBody> createState() => _DisplayUsersBodyState();
}

class _DisplayUsersBodyState extends State<HomeScreenBody> with RouteAware {
  MemberFilter _statusFilter = MemberFilter.all;
  late final TextEditingController _searchController;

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

  void _clearFilters() {
    _searchController.clear();
    setState(() => _statusFilter = MemberFilter.all);
    context.read<UserCubit>().filterUsers(userName: '');
  }

  @override
  Widget build(BuildContext context) {
    final isTablet = context.isExpandedWidth;
    return ImportFileListener(
      child: BlocListener<UserCubit, UserState>(
        listenWhen: (previous, current) => previous.actions != current.actions,
        listener: UserCubitListener.listen,
        child: GestureDetector(
          onTap: () => FocusScope.of(context).unfocus(),
          child: isTablet
              ? HomeTabletMasterDetail(
                  searchController: _searchController,
                  statusFilter: _statusFilter,
                  onFilterChanged: (filter) {
                    setState(() => _statusFilter = filter);
                  },
                  onClearFilters: _clearFilters,
                )
              : Padding(
                  padding: EdgeInsets.symmetric(
                    vertical: 5.sp(context),
                    horizontal: 5.sp(context),
                  ),
                  child: CustomScrollView(
                    slivers: [
                      BlocBuilder<UserCubit, UserState>(
                        buildWhen: (previous, current) =>
                            previous.users != current.users,
                        builder: (context, state) {
                          return SliverMainAxisGroup(
                            slivers: [
                              SummarySection(
                                totalMembers: state.usersCount,
                                activeMembers: state.activeUsers.length,
                                expiredMembers: state.inActiveUsers.length,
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
                      SearchAndMemberList(
                        searchController: _searchController,
                        statusFilter: _statusFilter,
                        onFilterChanged: (filter) {
                          setState(() => _statusFilter = filter);
                        },
                        onClearFilters: _clearFilters,
                      ),
                    ],
                  ),
                ),
        ),
      ),
    );
  }
}
