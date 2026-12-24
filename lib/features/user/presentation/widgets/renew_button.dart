import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:weider/core/extension/localization_on_string.dart';
import 'package:weider/core/theme/app_colors.dart';
import 'package:weider/features/user/data/models/user_model/user_model.dart';

import '../../../../core/extension/text_style_on_context.dart';
import '../../../../core/extension/with_color_on_text_style.dart';
import '../controllers/user_cubit/user_cubit.dart';
import 'renew_fom_widget/renew_membership_dialog.dart';

class RenewButton extends StatelessWidget {
  const RenewButton({
    super.key,
    required this.currentUser,
    this.compact = false,
  });
  final UserModel currentUser;
  final bool compact;
  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      style: ButtonStyle(
        backgroundColor: WidgetStatePropertyAll(AppColors.primary),
        padding: WidgetStatePropertyAll(
          compact
              ? const EdgeInsets.symmetric(horizontal: 12, vertical: 8)
              : const EdgeInsets.fromLTRB(16, 9.5, 16, 10.5),
        ),
        minimumSize: WidgetStatePropertyAll(Size.zero),
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        shape: WidgetStatePropertyAll(
          RoundedRectangleBorder(
            borderRadius: BorderRadiusGeometry.circular(8),
          ),
        ),
      ),

      onPressed: () {
        final userCubit = context.read<UserCubit>();

        showDialog(
          context: context,
          builder: (context) => BlocProvider.value(
            value: userCubit,
            child: RenewMembershipDialog(currentUser: currentUser),
          ),
        );
      },
      child: Text(
        context.l10n.renew,
        style: context.semiB14.withColor(AppColors.surface),
      ),
    );
  }
}
