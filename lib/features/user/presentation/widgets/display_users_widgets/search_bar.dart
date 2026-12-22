import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:weider/core/extension/localization_on_string.dart';
import 'package:weider/core/theme/app_colors.dart';
import 'package:weider/core/theme/app_layout.dart';
import 'package:weider/features/user/presentation/controllers/user_cubit/user_cubit.dart';
import 'package:weider/features/user/presentation/widgets/add_edit_users_widgets/text_input/custom_text_input_field.dart';

class SearchBar extends StatefulWidget {
  const SearchBar({super.key, this.controller});

  final TextEditingController? controller;

  @override
  State<SearchBar> createState() => _SearchBarState();
}

class _SearchBarState extends State<SearchBar> {
  late final TextEditingController _controller;
  late final bool _ownsController;

  @override
  void initState() {
    super.initState();
    _ownsController = widget.controller == null;
    _controller = widget.controller ?? TextEditingController();
  }

  @override
  void dispose() {
    if (_ownsController) {
      _controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<TextEditingValue>(
      valueListenable: _controller,
      builder: (context, value, _) {
        return CustomTextInputField(
          controller: _controller,
          isSearch: true,
          maxLines: 1,
          textInputAction: TextInputAction.search,
          onChanged: (input) {
            context.read<UserCubit>().filterUsers(userName: input);
          },
          suffixIcon: value.text.isNotEmpty
              ? IconButton(
                  tooltip: context.l10n.clearFilters,
                  onPressed: () {
                    _controller.clear();
                    context.read<UserCubit>().filterUsers(userName: '');
                  },
                  icon: const Icon(
                    Icons.close_rounded,
                    color: AppColors.primaryLighter,
                  ),
                )
              : null,
          label: context.l10n.searchByName,
          hint: context.l10n.searchHint,
          borderRadius: BorderRadius.circular(AppLayout.radiusLg),
          fillColor: AppColors.surfaceVariant,
        );
      },
    );
  }
}
