import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:weider/core/constants/reg_ex.dart';
import 'package:weider/core/extension/localization_on_string.dart';
import 'package:weider/features/user/presentation/controllers/user_form_cubit/user_form_cubit.dart';
import 'package:weider/features/user/presentation/widgets/add_edit_users_widgets/form_section_card.dart';
import 'package:weider/features/user/presentation/widgets/add_edit_users_widgets/text_input/custom_text_input_field.dart';

class PersonalDetailsSection extends StatelessWidget {
  const PersonalDetailsSection({
    super.key,
    required this.nameController,
    required this.phoneController,
    required this.isModify,
  });

  final TextEditingController nameController;
  final TextEditingController phoneController;
  final bool isModify;

  @override
  Widget build(BuildContext context) {
    return FormSectionCard(
      title: context.l10n.personalDetails,
      children: [
        CustomTextInputField(
          controller: nameController,
          label: context.l10n.fullName,
          hint: 'John Doe',
          textInputAction: TextInputAction.next,
          onFieldSubmitted: (_) => FocusScope.of(context).nextFocus(),
          isModify: isModify,
          validator: (input) {
            if (input == null || input.isEmpty) {
              return context.l10n.nameRequiredValidation;
            }
            if (!RegEx.nameExpression.hasMatch(input)) {
              return context.l10n.nameSymbolsValidation;
            }
            return null;
          },
          onChanged: (value) {
            context.read<UserFormCubit>().updateName(value);
          },
        ),
        CustomTextInputField(
          controller: phoneController,
          keyboardType: TextInputType.phone,
          textInputAction: TextInputAction.next,
          onFieldSubmitted: (_) => FocusScope.of(context).nextFocus(),
          label: context.l10n.phoneNumberInput,
          hint: '+20 155 248 3586',
          isModify: isModify,
          inputFormatters: [
            FilteringTextInputFormatter.digitsOnly,
            LengthLimitingTextInputFormatter(11),
          ],
          validator: (input) {
            if (input == null || input.isEmpty) {
              return null;
            }
            if (input.length < 11) {
              return context.l10n.phoneNumberValidation;
            }
            return null;
          },
          onChanged: (value) {
            context.read<UserFormCubit>().updatePhoneNumber(value);
          },
        ),
      ],
    );
  }
}
