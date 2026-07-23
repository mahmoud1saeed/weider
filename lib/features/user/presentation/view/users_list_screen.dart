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
  int currentChoice = 0;
  List<UserModel> usersList = [];

  @override
  void initState() {
    super.initState();
    currentChoice = widget.initOption;
  }

  setInitValue(index, state) {
    switch (index) {
      case 0:
        usersList = List.from(state.users.values);
        break;
      case 1:
        usersList = List.from(state.activeUsers);
        break;
      case 2:
        usersList = List.from(state.inActiveUsers);
        break;
    }
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.commandCenter)),

      body: BlocBuilder<UserCubit, UserState>(
        builder: (context, state) {
          setInitValue(currentChoice, state);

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
                            setState(() {
                              currentChoice = index;
                            });
                            setInitValue(currentChoice, state);
                          },
                        ),
                      ),
                    ),
                  ),
                ),
                SliverGap(24),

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
        padding: EdgeInsets.symmetric(vertical: 12),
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

// class UserMiniCard extends StatelessWidget {
//   const UserMiniCard({super.key, required this.user});
//   final UserModel user;
//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       decoration: BoxDecoration(
//         color: AppColors.surface,
//         borderRadius: BorderRadius.circular(16),
//         border: Border.all(color: AppColors.neutralBorder, width: .25),
//       ),
//       padding: EdgeInsets.all(16),
//       child: Column(
//         spacing: 16,
//         children: [
//           Row(
//             mainAxisAlignment: MainAxisAlignment.spaceBetween,

//             children: [
//               Row(
//                 spacing: 16,
//                 children: [
//                   if (user.imagePath != null)
//                     ClipRRect(
//                       borderRadius: BorderRadiusGeometry.circular(32),
//                       child: Image.file(
//                         File(user.imagePath!),
//                         cacheWidth: 70,
//                         cacheHeight: 70,
//                       ),
//                     ),

//                   Text(
//                     user.name,
//                     style: context.semiB20.withColor(AppColors.white),
//                   ),
//                 ],
//               ),

//               Container(
//                 padding: EdgeInsets.all(8),
//                 decoration: BoxDecoration(
//                   color: AppColors.surfaceVariant,
//                   border: Border.all(color: AppColors.primary, width: .25),
//                   borderRadius: BorderRadius.circular(16),
//                   boxShadow: [
//                     BoxShadow(
//                       blurRadius: 2.5,
//                       color: AppColors.primary,
//                       spreadRadius: .02,
//                     ),
//                   ],
//                 ),
//                 child: Text(
//                   "${user.endDate.expireDay} days left",
//                   style: context.semiB16.withColor(AppColors.primary),
//                 ),
//               ),
//             ],
//           ),
//           if (user.phone != null) PhoneWithContacts(phoneNumber: user.phone!),
//         ],
//       ),
//     );
//   }
// }
