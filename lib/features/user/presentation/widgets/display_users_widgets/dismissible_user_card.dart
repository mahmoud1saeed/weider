import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:weider/core/extension/localization_on_string.dart';
import 'package:weider/core/extension/text_style_on_context.dart';
import 'package:weider/core/theme/app_colors.dart';
import 'package:weider/features/user/data/models/user_model/user_model.dart';
import 'package:weider/features/user/presentation/controllers/user_cubit/user_cubit.dart';
import 'package:weider/features/user/presentation/widgets/display_users_widgets/UserCard/user_card.dart';

class DismissibleUserCard extends StatelessWidget {
  const DismissibleUserCard({
    super.key,
    required this.users,
    required this.index,
  });
  final List<UserModel> users;
  final int index;
  @override
  Widget build(BuildContext context) {
    return Dismissible(
      key: ValueKey(users[index].id),
      dismissThresholds: {DismissDirection.endToStart: 0.3},
      onUpdate: (details) {
        if (details.progress == .33) {}
      },
      background: Container(
        margin: EdgeInsets.only(bottom: 16),
        decoration: BoxDecoration(
          color: Colors.red,
          borderRadius: BorderRadius.circular(16),
        ),
        alignment: Alignment(.8, 0),
        child: Icon(Icons.delete),
      ),
      direction: DismissDirection.endToStart,

      confirmDismiss: (direction) async {
        return await showDialog(
          context: context,
          builder: (context) => AlertDialog(
            backgroundColor: AppColors.surface,
            content: Text(
              context.l10n.removeUserConfirmation(users[index].name),
              style: context.semiB16.copyWith(color: AppColors.lightGray),
            ),
            title: Text(
              context.l10n.removeUser,
              style: context.semiB18.copyWith(color: AppColors.errorDark),
            ),
            actionsAlignment: MainAxisAlignment.spaceEvenly,
            actions: [
              ElevatedButton(
                style: ButtonStyle(
                  backgroundColor: WidgetStatePropertyAll(AppColors.expireColor),
                ),
                onPressed: () {
                  Navigator.pop(context, true);
                },
                child: Text(context.l10n.remove),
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

      child: UserCard(userModel: users[index]),
    );
  }
}
