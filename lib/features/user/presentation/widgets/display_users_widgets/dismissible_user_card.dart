import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:weider/core/extension/localization_on_string.dart';
import 'package:weider/core/extension/text_style_on_context.dart';
import 'package:weider/core/extension/with_color_on_text_style.dart';
import 'package:weider/core/theme/app_colors.dart';
import 'package:weider/core/theme/app_layout.dart';
import 'package:weider/features/user/data/models/user_model/user_model.dart';
import 'package:weider/features/user/presentation/controllers/user_cubit/user_cubit.dart';
import 'package:weider/features/user/presentation/widgets/display_users_widgets/UserCard/user_card.dart';

class DismissibleUserCard extends StatelessWidget {
  const DismissibleUserCard({
    super.key,
    required this.users,
    required this.index,
    this.margin = const EdgeInsets.only(bottom: AppLayout.lg),
    this.highlightSelection = false,
    this.onTap,
  });
  final List<UserModel> users;
  final int index;
  final EdgeInsetsGeometry margin;
  final bool highlightSelection;
  final VoidCallback? onTap;
  @override
  Widget build(BuildContext context) {
    return Dismissible(
      key: ValueKey(users[index].id),
      dismissThresholds: const {DismissDirection.endToStart: 0.3},
      background: Container(
        margin: margin,
        padding: const EdgeInsetsDirectional.only(end: AppLayout.lg),
        decoration: BoxDecoration(
          color: AppColors.errorDark,
          borderRadius: BorderRadius.circular(AppLayout.radiusLg),
        ),
        alignment: AlignmentDirectional.centerEnd,
        child: const Icon(Icons.delete_outline, color: AppColors.white),
      ),
      direction: DismissDirection.endToStart,

      confirmDismiss: (direction) async {
        return await showDialog(
          context: context,
          builder: (context) => AlertDialog(
            backgroundColor: AppColors.surface,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadiusGeometry.circular(16),
              side: BorderSide(color: AppColors.olive),
            ),
            content: Text(
              context.l10n.removeUserConfirmation(users[index].name),
              style: context.semiB16.copyWith(color: AppColors.lightGray),
            ),
            title: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              spacing: 16,
              children: [
                CircleAvatar(
                  backgroundColor: AppColors.expireColor,
                  radius: 26,
                  child: Icon(
                    Icons.warning_amber_outlined,
                    color: AppColors.primaryLighter,
                    size: 28,
                  ),
                ),
                Text(
                  context.l10n.removeUser,
                  style: context.semiB20.copyWith(color: AppColors.errorDark),
                ),
              ],
            ),
            actionsAlignment: MainAxisAlignment.spaceEvenly,
            actionsOverflowDirection: VerticalDirection.up,
            actions: [
              ElevatedButton(
                style: ButtonStyle(
                  backgroundColor: WidgetStatePropertyAll(AppColors.errorLight),

                  shadowColor: WidgetStatePropertyAll(AppColors.errorLight),
                  elevation: WidgetStatePropertyAll(2),
                ),
                onPressed: () {
                  Navigator.pop(context, true);
                },
                child: Text(
                  context.l10n.remove,
                  style: context.med14.withColor(AppColors.expireColor),
                ),
              ),
              ElevatedButton(
                style: ButtonStyle(
                  backgroundColor: WidgetStatePropertyAll(
                    AppColors.surfaceVariant,
                  ),
                ),
                onPressed: () {
                  Navigator.pop(context, false);
                },
                child: Text(context.l10n.cancel),
              ),
            ],
          ),
        );
      },
      onDismissed: (direction) async {
        await context.read<UserCubit>().removeUser(id: users[index].id);
      },
      behavior: HitTestBehavior.opaque,

      child: highlightSelection
          ? BlocSelector<UserCubit, UserState, bool>(
              selector: (state) => state.selectedUserId == users[index].id,
              builder: (context, isSelected) => UserCard(
                userModel: users[index],
                margin: margin,
                isSelected: isSelected,
                onTap: onTap,
              ),
            )
          : UserCard(userModel: users[index], margin: margin, onTap: onTap),
    );
  }
}
