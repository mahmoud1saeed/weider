import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';
import 'package:weider/core/extension/device_info_on_num.dart';
import 'package:weider/core/extension/localization_on_string.dart';
import 'package:weider/core/extension/text_style_on_context.dart';
import 'package:weider/core/extension/with_color_on_text_style.dart';
import 'package:weider/core/theme/app_colors.dart';
import 'package:weider/core/utils/custom_snack_bar.dart';
import 'package:weider/features/user/presentation/controllers/user_cubit/user_cubit.dart';
import 'package:weider/features/user/presentation/widgets/add_edit_users_widgets/text_input/custom_text_input_field.dart';

import '../../../../../main.dart';
import '../../../../sharing_file/presentation/controllers/import_file/import_file_cubit.dart';
import '../../../../sharing_file/presentation/widgets/dialogs/import_progress_dialog.dart';
import 'attention_required_section.dart';
import 'data_list_view.dart';
import 'summary_section.dart';

class HomeScreenBody extends StatefulWidget {
  const HomeScreenBody({super.key});

  @override
  State<HomeScreenBody> createState() => _DisplayUsersBodyState();
}

class _DisplayUsersBodyState extends State<HomeScreenBody> with RouteAware {
  // int _total;
  // int _filteredNumber;
  bool _isImportDialogOpen = false;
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
  void didPush() {
    context.read<UserCubit>().getAllUsers();

    super.didPush();
  }

  @override
  void initState() {
    super.initState();
    context.read<UserCubit>().getAllUsers();
    _searchController = TextEditingController();
  }

  @override
  void dispose() {
    super.dispose();
    _searchController.dispose();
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
        child: RefreshIndicator(
          onRefresh: () async {
            context.read<UserCubit>().getAllUsers();
          },
          child: Padding(
            padding: EdgeInsets.symmetric(
              vertical: 5.sp(context),
              horizontal: 5.sp(context),
            ),
            child: CustomScrollView(
              slivers: [
                BlocBuilder<UserCubit, UserState>(
                  builder: (context, state) {
                    return SliverMainAxisGroup(
                      slivers: [
                        SummarySection(
                          totalMembers: state.usersCount,
                          activeMembers: state.activeUsers.length,
                          expiredMembers: state.inActiveUsers.length,
                          monthRevenue: state.totalMonthPrice,
                        ),
                        SliverGap(24),
                        SliverToBoxAdapter(
                          child: AttentionRequiredSection(
                            activeUsers: state.activeUsers,
                          ),
                        ),
                        SliverGap(24),
                      ],
                    );
                  },
                ),

                _SearchAndMemberList(),
              ],
            ),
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
  @override
  Widget build(BuildContext context) {
    return SliverMainAxisGroup(
      slivers: [
        SliverToBoxAdapter(
          child: Text(
            context.l10n.allMembers,
            style: context.semiB20.withColor(AppColors.white),
          ),
        ),
        SliverGap(8),
        _SearchBar(),
        SliverGap(16),
        DataListView(),
        SliverGap(24),
      ],
    );
  }
}

class _SearchBar extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return SliverToBoxAdapter(
      child: CustomTextInputField(
        isSearch: true,
        maxLines: 1,
        onChanged: (input) {
          context.read<UserCubit>().filterUsers(userName: input);
        },
        label: context.l10n.searchByName,
        hint: context.l10n.searchHint,
        borderRadius: BorderRadius.circular(26),
        fillColor: AppColors.surfaceVariant,
        
      ),
    );
  }
}
