import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:weider/core/extension/localization_on_string.dart';
import 'package:weider/features/user/data/models/user_form_dto.dart';
import 'package:weider/features/user/presentation/controllers/user_form_cubit/user_form_cubit.dart';
import 'package:weider/features/user/presentation/widgets/add_edit_users_widgets/form_section_card.dart';
import 'package:weider/features/user/presentation/widgets/add_edit_users_widgets/interval_selection.dart';
import 'package:weider/features/user/presentation/widgets/add_edit_users_widgets/text_input/custom_text_input_field.dart';
import 'package:weider/features/user/presentation/widgets/payment/payment_mode_selector.dart';

class SubscriptionPlanSection extends StatelessWidget {
  const SubscriptionPlanSection({
    super.key,
    required this.startDateController,
    required this.priceController,
    required this.isModify,
    required this.hideNotesField,
    required this.onPickStartDate,
  });

  final TextEditingController startDateController;
  final TextEditingController priceController;
  final bool isModify;
  final bool hideNotesField;
  final VoidCallback onPickStartDate;

  @override
  Widget build(BuildContext context) {
    return FormSectionCard(
      title: context.l10n.subscriptionPlan,
      children: [
        const IntervalSelection(),
        CustomTextInputField(
          controller: startDateController,
          isDate: true,
          textInputAction: TextInputAction.next,
          isModify: isModify,
          onTap: onPickStartDate,
          label: context.l10n.startDate,
          hint: context.l10n.subscriptionPlanHint,
          validator: (input) {
            if (input == null || input.isEmpty) {
              return context.l10n.startDateRequiredValidation;
            }
            return null;
          },
        ),
        CustomTextInputField(
          controller: priceController,
          keyboardType: TextInputType.number,
          textInputAction: hideNotesField
              ? TextInputAction.done
              : TextInputAction.next,
          onFieldSubmitted: (_) {
            if (!hideNotesField) {
              FocusScope.of(context).nextFocus();
            }
          },
          label: context.l10n.price,
          hint: '200 EGP',
          isModify: isModify,
          inputFormatters: [
            FilteringTextInputFormatter.digitsOnly,
            LengthLimitingTextInputFormatter(5),
          ],
          validator: (input) {
            if (input == null || input.isEmpty) {
              return null;
            }
            if (double.tryParse(input) == null) {
              return context.l10n.price;
            }
            return null;
          },
          onChanged: (value) {
            log('value $value');
            context.read<UserFormCubit>().updatePrice(
              double.tryParse(value) ?? 0,
            );
          },
        ),
        if (isModify)
          BlocBuilder<UserFormCubit, UserFormDto>(
            buildWhen: (prev, curr) =>
                prev.paymentMode != curr.paymentMode ||
                prev.initialAmountPaid != curr.initialAmountPaid ||
                prev.paymentDueDate != curr.paymentDueDate,
            builder: (context, formState) {
              final formCubit = context.read<UserFormCubit>();
              return PaymentModeSelector(
                mode: formState.paymentMode,
                initialAmountPaid: formState.initialAmountPaid,
                paymentDueDate: formState.paymentDueDate,
                onModeChanged: formCubit.updatePaymentMode,
                onAmountPaidChanged: formCubit.updateInitialAmountPaid,
                onDueDateChanged: formCubit.updatePaymentDueDate,
              );
            },
          ),
      ],
    );
  }
}
