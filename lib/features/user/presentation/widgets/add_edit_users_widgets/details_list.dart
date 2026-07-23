import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:weider/core/constants/reg_ex.dart';
import 'package:weider/core/extension/localization_on_string.dart';
import 'package:weider/core/extension/text_style_on_context.dart';
import 'package:weider/core/extension/with_color_on_text_style.dart';
import 'package:weider/core/theme/app_colors.dart';
import 'package:weider/features/user/presentation/widgets/add_edit_users_widgets/interval_selection.dart';
import 'package:weider/features/user/presentation/widgets/add_edit_users_widgets/text_input/custom_text_input_field.dart';

import '../../../data/models/user_model/user_model.dart';

class DetailsList extends StatefulWidget {
  const DetailsList({
    super.key,
    this.userModel,
    required this.formState,
    required this.nameController,
    required this.startController,
    required this.phoneController,
    required this.intervalController,
    required this.priceController,
    required this.noteController,
  });
  final UserModel? userModel;
  final GlobalKey<FormState> formState;
  final TextEditingController nameController,
      startController,
      phoneController,
      intervalController,
      priceController,
      noteController;
  @override
  State<DetailsList> createState() => _DetailsListState();
}

class _DetailsListState extends State<DetailsList> {
  late bool addNote;

  @override
  void initState() {
    super.initState();
    addNote = widget.userModel?.note == null;
  }

  Future<DateTime> _subDate() async {
    final currDate = DateTime.now();
    return await showDatePicker(
          context: context,
          firstDate: currDate.subtract(Duration(days: 2 * 365)),
          lastDate: DateTime.now().add(Duration(days: 365)),
          initialDate: widget.userModel?.startDate,
        ) ??
        widget.userModel?.startDate ??
        currDate;
  }

  @override
  Widget build(BuildContext context) {

    return Container(
      decoration: BoxDecoration(borderRadius: BorderRadius.circular(12)),
      child: Form(
        key: widget.formState,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 24,

          children: <Widget>[
            Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                color: AppColors.surfaceVariant,
              ),
              padding: EdgeInsets.all(24),

              child: Column(
                spacing: 24,
                children: [
                  Row(
                    spacing: 12,
                    children: [
                      Container(width: 4, height: 25, color: AppColors.primary),
                      Text(
                        context.l10n.personalDetails,
                        style: context.semiB20.withColor(AppColors.white),
                      ),
                    ],
                  ),

                  //* الاسم
                  CustomTextInputField(
                    controller: widget.nameController,
                    label: context.l10n.fullName,
                    hint: 'John Doe',
                    isModify: widget.userModel == null,
                    validator: (input) {
                      if (input == null || input.isEmpty) {
                        return context.l10n.nameRequiredValidation;
                      }
                      if (!RegEx.nameExpression.hasMatch(input)) {
                        return context.l10n.nameSymbolsValidation;
                      }
                      return null;
                    },
                  ),

                  //* رقم الهاتف
                  CustomTextInputField(
                    controller: widget.phoneController,
                    keyboardType: TextInputType.phone,
                    label: context.l10n.phoneNumberInput,
                    hint: '+20 155 248 3586',
                    isModify: widget.userModel == null,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      LengthLimitingTextInputFormatter(11),
                    ],
                    validator: (input) {
                      if (input == null || input.isEmpty) {
                        return null;
                      } else if (input.length < 11) {
                        return context.l10n.phoneNumberValidation;
                      }
                      return null;
                    },
                  ),
                ],
              ),
            ),

            Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                color: AppColors.surfaceVariant,
              ),
              padding: EdgeInsets.all(24),

              child: Column(
                spacing: 24,
                children: [
                  Row(
                    spacing: 12,
                    children: [
                      Container(width: 4, height: 25, color: AppColors.primary),
                      Text(
                        context.l10n.subscriptionPlan,
                        style: context.semiB20.withColor(AppColors.white),
                      ),
                    ],
                  ),
                  //* مدة الاشتراك
                  IntervalSelection(
                    intervalController: widget.intervalController,
                    initSelection:
                        widget.userModel?.intervalTime?.intervalByMonth,
                  ),

                  //* بداية الاشتراك
                  CustomTextInputField(
                    controller: widget.startController,
                    isDate: true,
                    isModify: widget.userModel == null,
                    onTap: () async {
                      final DateTime initDateTime = await _subDate();
                      widget.startController.text = initDateTime
                          .toString()
                          .split(' ')[0];
                    },
                    label: context.l10n.startDate,
                    hint: context.l10n.subscriptionPlanHint,
                    validator: (input) {
                      if (input == null || input.isEmpty) {
                        return context.l10n.startDateRequiredValidation;
                      }
                      return null;
                    },
                  ),

                  //* سعر الاشتراك
                  CustomTextInputField(
                    controller: widget.priceController,
                    keyboardType: TextInputType.phone,
                    label: context.l10n.price,
                    hint: '200 EGP',
                    isModify: widget.userModel == null,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      LengthLimitingTextInputFormatter(4),
                    ],
                  ),
                ],
              ),
            ),
            Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                color: AppColors.surfaceVariant,
              ),
              padding: EdgeInsets.all(24),

              child: Column(
                spacing: 16,
                children: [
                  Row(
                    spacing: 12,
                    children: [
                      Container(width: 4, height: 25, color: AppColors.primary),
                      Text(
                        context.l10n.administrativeNotes,
                        style: context.semiB20.withColor(AppColors.white),
                      ),
                    ],
                  ),
                  if (!addNote)
                    CustomTextInputField(
                      controller: widget.noteController,
                      label: context.l10n.internalRemarks,
                      hint: """
Injuries, goals, or specific dietary 
requirements...
            """,
                      isModify: widget.userModel == null,
                    ),
                  TextButton(
                    onPressed: () {
                      setState(() {
                        if (!addNote) {
                          widget.noteController.clear();
                        }

                        addNote = !addNote;
                      });
                    },
                    child: Text(
                      addNote ? context.l10n.addNotes : context.l10n.removeNotes,
                      style: context.reg12.copyWith(color: AppColors.primary),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
