import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:weider/core/extension/localization_on_string.dart';
import 'package:weider/core/theme/app_colors.dart';
import 'package:weider/features/user/presentation/controllers/user_cubit/user_cubit.dart';
import 'package:weider/features/user/presentation/widgets/add_edit_users_widgets/text_input/custom_text_input_field.dart';

class SearchBar extends StatelessWidget {
  const SearchBar({super.key, this.controller});

  final TextEditingController? controller;

  @override
  Widget build(BuildContext context) {
    return CustomTextInputField(
      controller: controller,
      isSearch: true,
      maxLines: 1,
      onChanged: (input) {
        context.read<UserCubit>().filterUsers(userName: input);
      },
      label: context.l10n.searchByName,
      hint: context.l10n.searchHint,
      borderRadius: BorderRadius.circular(26),
      fillColor: AppColors.surfaceVariant,
    );
  }
}
