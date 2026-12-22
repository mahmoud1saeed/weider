import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';
import 'package:weider/core/extension/localization_on_string.dart';
import 'package:weider/core/extension/text_style_on_context.dart';
import 'package:weider/core/extension/with_color_on_text_style.dart';
import 'package:weider/core/theme/app_colors.dart';
import 'package:weider/features/user/data/models/user_model/user_model.dart';
import 'package:weider/features/user/presentation/controllers/user_cubit/user_cubit.dart';
import 'package:weider/features/user/presentation/widgets/display_users_widgets/UserCard/user_card.dart';

enum UserStatus {
  all,
  active,
  inActive;

  String title(BuildContext context) {
    switch (this) {
      case UserStatus.all:
        return context.l10n.all;
      case UserStatus.active:
        return context.l10n.activeStatus;
      case UserStatus.inActive:
        return context.l10n.inactiveStatus;
    }
  }
}

class UsersListScreen extends StatefulWidget {
  const UsersListScreen({super.key, required this.initOption});
  final int initOption;
  @override
  State<UsersListScreen> createState() => _UsersListScreenState();
}

class _UsersListScreenState extends State<UsersListScreen> {
  late int currentChoice;

  @override
  void initState() {
    super.initState();
    currentChoice = widget.initOption;
  }

  List<UserModel> _selectedUsers(UserState state) {
    return switch (currentChoice) {
      1 => state.activeUsers,
      2 => state.inActiveUsers,
      _ => state.users.values.toList(growable: false),
    };
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.commandCenter)),

      body: BlocBuilder<UserCubit, UserState>(
        buildWhen: (previous, current) => previous.users != current.users,
        builder: (context, state) {
          final usersList = _selectedUsers(state);

          return Padding(
            padding: const EdgeInsets.all(16.0),
            child: CustomScrollView(
              slivers: [
                SliverToBoxAdapter(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    spacing: 16,
                    children: List.generate(
                      3,
                      (index) => Expanded(
                        child: UserStatusChoice(
                          title: UserStatus.values[index].title(context),
                          isActive: currentChoice == index,
                          onTap: () {
                            if (currentChoice == index) return;
                            setState(() {
                              currentChoice = index;
                            });
                          },
                        ),
                      ),
                    ),
                  ),
                ),
                const SliverGap(24),

                SliverList.builder(
                  itemCount: usersList.length,
                  itemBuilder: (context, index) =>
                      UserCard(userModel: usersList[index]),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class UserStatusChoice extends StatelessWidget {
  const UserStatusChoice({
    super.key,
    required this.title,
    required this.isActive,
    required this.onTap,
  });
  final String title;
  final bool isActive;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(24),
      onTap: onTap,
      child: Container(
        alignment: AlignmentGeometry.center,
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          color: isActive ? AppColors.primary : AppColors.surfaceBright,
        ),
        child: Text(
          title,
          style: context.semiB16.withColor(
            !isActive ? AppColors.primary : AppColors.surfaceBright,
          ),
        ),
      ),
    );
  }
}
