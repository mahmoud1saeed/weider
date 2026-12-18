import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:weider/core/constants/reg_ex.dart';
import 'package:weider/core/extension/extension_on_date_time.dart';
import 'package:weider/core/extension/localization_on_string.dart';
import 'package:weider/core/extension/text_style_on_context.dart';
import 'package:weider/core/extension/with_color_on_text_style.dart';
import 'package:weider/core/theme/app_colors.dart';
import 'package:weider/core/theme/app_layout.dart';
import 'package:weider/features/user/data/models/user_form_dto.dart';
import 'package:weider/features/user/data/models/user_model/user_model.dart';
import 'package:weider/features/user/presentation/controllers/user_form_cubit/user_form_cubit.dart';
import 'package:weider/features/user/presentation/widgets/add_edit_users_widgets/interval_selection.dart';
import 'package:weider/features/user/presentation/widgets/add_edit_users_widgets/text_input/custom_text_input_field.dart';

class DetailsList extends StatefulWidget {
  const DetailsList({super.key, this.userModel, required this.formState});

  final UserModel? userModel;
  final GlobalKey<FormState> formState;

  @override
  State<DetailsList> createState() => _DetailsListState();
}

class _DetailsListState extends State<DetailsList> {
  late final TextEditingController _nameController;
  late final TextEditingController _phoneController;
  late final TextEditingController _startDateController;
  late final TextEditingController _priceController;
  late final TextEditingController _notesController;

  bool addNote = false;

  @override
  void initState() {
    super.initState();

    final state = context.read<UserFormCubit>().state;

    _nameController = TextEditingController(text: state.name ?? '');

    _phoneController = TextEditingController(text: state.phoneNumber ?? '');

    _startDateController = TextEditingController(
      text: state.startDate?.toFullYearMonthDay ?? '',
    );

    _priceController = TextEditingController(
      text: state.price?.toString() ?? '',
    );

    _notesController = TextEditingController(text: state.notes ?? '');
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _startDateController.dispose();
    _priceController.dispose();
    _notesController.dispose();

    super.dispose();
  }

  Future<DateTime> _showDatePicker() async {
    final currDate = DateTime.now();
    final initialDate =
        context.read<UserFormCubit>().state.startDate ?? currDate;

    return await showDatePicker(
          context: context,
          firstDate: currDate.subtract(const Duration(days: 2 * 365)),
          lastDate: currDate.add(const Duration(days: 365)),
          initialDate: initialDate,
        ) ??
        initialDate;
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocListener(
      listeners: [
        BlocListener<UserFormCubit, UserFormDto>(
          listenWhen: (previous, current) => previous.name != current.name,
          listener: (context, state) {
            if (_nameController.text != (state.name ?? '')) {
              _nameController.text = state.name ?? '';
            }
          },
        ),

        BlocListener<UserFormCubit, UserFormDto>(
          listenWhen: (previous, current) =>
              previous.phoneNumber != current.phoneNumber,
          listener: (context, state) {
            if (_phoneController.text != (state.phoneNumber ?? '')) {
              _phoneController.text = state.phoneNumber ?? '';
            }
          },
        ),

        BlocListener<UserFormCubit, UserFormDto>(
          listenWhen: (previous, current) =>
              previous.startDate != current.startDate,
          listener: (context, state) {
            final value = state.startDate?.toFullYearMonthDay ?? '';

            if (_startDateController.text != value) {
              _startDateController.text = value;
            }
          },
        ),

        // BlocListener<UserFormCubit, UserFormDto>(
        //   listenWhen: (previous, current) => previous.price != current.price,
        //   listener: (context, state) {
        //     final value = state.price?.toString() ?? '';

        //     if (_priceController.text != value) {
        //       _priceController.text = value;
        //     }
        //   },
        // ),
        BlocListener<UserFormCubit, UserFormDto>(
          listenWhen: (previous, current) => previous.notes != current.notes,
          listener: (context, state) {
            final value = state.notes ?? '';

            if (_notesController.text != value) {
              _notesController.text = value;
            }
          },
        ),
      ],
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppLayout.radiusMd),
        ),
        child: Form(
          key: widget.formState,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: AppLayout.xl,
            children: [
              Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(AppLayout.radiusMd),
                  color: AppColors.surfaceVariant,
                ),
                padding: const EdgeInsetsDirectional.all(AppLayout.xl),
                child: Column(
                  spacing: AppLayout.xl,
                  children: [
                    Row(
                      spacing: AppLayout.md,
                      children: [
                        Container(
                          width: 4,
                          height: 25,
                          color: AppColors.primary,
                        ),
                        Expanded(
                          child: Text(
                            context.l10n.personalDetails,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: context.semiB20.withColor(AppColors.white),
                          ),
                        ),
                      ],
                    ),

                    // Name
                    CustomTextInputField(
                      controller: _nameController,
                      label: context.l10n.fullName,
                      hint: 'John Doe',
                      textInputAction: TextInputAction.next,
                      onFieldSubmitted: (_) =>
                          FocusScope.of(context).nextFocus(),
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
                      onChanged: (value) {
                        context.read<UserFormCubit>().updateName(value);
                      },
                    ),

                    // Phone
                    CustomTextInputField(
                      controller: _phoneController,
                      keyboardType: TextInputType.phone,
                      textInputAction: TextInputAction.next,
                      onFieldSubmitted: (_) =>
                          FocusScope.of(context).nextFocus(),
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
                ),
              ),

              Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(AppLayout.radiusMd),
                  color: AppColors.surfaceVariant,
                ),
                padding: const EdgeInsetsDirectional.all(AppLayout.xl),
                child: Column(
                  spacing: AppLayout.xl,
                  children: [
                    Row(
                      spacing: AppLayout.md,
                      children: [
                        Container(
                          width: 4,
                          height: 25,
                          color: AppColors.primary,
                        ),
                        Expanded(
                          child: Text(
                            context.l10n.subscriptionPlan,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: context.semiB20.withColor(AppColors.white),
                          ),
                        ),
                      ],
                    ),

                    const IntervalSelection(),

                    // Start Date
                    CustomTextInputField(
                      controller: _startDateController,
                      isDate: true,
                      textInputAction: TextInputAction.next,
                      isModify: widget.userModel == null,
                      onTap: () async {
                        final date = await _showDatePicker();

                        if (!context.mounted) return;

                        context.read<UserFormCubit>().updateStartDate(date);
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

                    // Price
                    CustomTextInputField(
                      controller: _priceController,
                      keyboardType: TextInputType.number,
                      textInputAction: addNote
                          ? TextInputAction.done
                          : TextInputAction.next,
                      onFieldSubmitted: (_) {
                        if (!addNote) {
                          FocusScope.of(context).nextFocus();
                        }
                      },
                      label: context.l10n.price,
                      hint: '200 EGP',
                      isModify: widget.userModel == null,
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
                        log("value $value");
                        context.read<UserFormCubit>().updatePrice(
                          double.tryParse(value) ?? 0,
                        );
                      },
                    ),
                  ],
                ),
              ),

              Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(AppLayout.radiusMd),
                  color: AppColors.surfaceVariant,
                ),
                padding: const EdgeInsetsDirectional.all(AppLayout.xl),
                child: Column(
                  spacing: AppLayout.lg,
                  children: [
                    Row(
                      spacing: AppLayout.md,
                      children: [
                        Container(
                          width: 4,
                          height: 25,
                          color: AppColors.primary,
                        ),
                        Expanded(
                          child: Text(
                            context.l10n.administrativeNotes,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: context.semiB20.withColor(AppColors.white),
                          ),
                        ),
                      ],
                    ),

                    if (!addNote)
                      CustomTextInputField(
                        controller: _notesController,
                        textInputAction: TextInputAction.done,
                        label: context.l10n.internalRemarks,
                        hint: '''
Injuries, goals, or specific dietary
requirements...
''',
                        isModify: widget.userModel == null,
                        onChanged: (value) {
                          context.read<UserFormCubit>().updateNotes(value);
                        },
                      ),

                    TextButton(
                      onPressed: () {
                        setState(() {
                          if (!addNote) {
                            context.read<UserFormCubit>().updateNotes('');

                            _notesController.clear();
                          }

                          addNote = !addNote;
                        });
                      },
                      child: Text(
                        addNote
                            ? context.l10n.addNotes
                            : context.l10n.removeNotes,
                        style: context.reg12.copyWith(color: AppColors.primary),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
