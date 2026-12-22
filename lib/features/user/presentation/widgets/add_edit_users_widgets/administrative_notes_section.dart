import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:weider/core/extension/localization_on_string.dart';
import 'package:weider/core/extension/text_style_on_context.dart';
import 'package:weider/core/theme/app_colors.dart';
import 'package:weider/core/theme/app_layout.dart';
import 'package:weider/features/user/presentation/controllers/user_form_cubit/user_form_cubit.dart';
import 'package:weider/features/user/presentation/widgets/add_edit_users_widgets/form_section_card.dart';
import 'package:weider/features/user/presentation/widgets/add_edit_users_widgets/text_input/custom_text_input_field.dart';

class AdministrativeNotesSection extends StatelessWidget {
  const AdministrativeNotesSection({
    super.key,
    required this.notesController,
    required this.isModify,
    required this.hideNotesField,
    required this.onToggleNotes,
  });

  final TextEditingController notesController;
  final bool isModify;
  final bool hideNotesField;
  final VoidCallback onToggleNotes;

  @override
  Widget build(BuildContext context) {
    return FormSectionCard(
      title: context.l10n.administrativeNotes,
      spacing: AppLayout.lg,
      children: [
        if (!hideNotesField)
          CustomTextInputField(
            controller: notesController,
            textInputAction: TextInputAction.done,
            label: context.l10n.internalRemarks,
            hint: '''
Injuries, goals, or specific dietary
requirements...
''',
            isModify: isModify,
            onChanged: (value) {
              context.read<UserFormCubit>().updateNotes(value);
            },
          ),
        TextButton(
          onPressed: onToggleNotes,
          child: Text(
            hideNotesField ? context.l10n.addNotes : context.l10n.removeNotes,
            style: context.reg12.copyWith(color: AppColors.primary),
          ),
        ),
      ],
    );
  }
}
