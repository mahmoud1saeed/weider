import 'dart:collection';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:weider/core/extension/localization_on_string.dart';
import 'package:weider/core/extension/text_style_on_context.dart';
import 'package:weider/core/responsive/device_info.dart';
import 'package:weider/core/theme/app_colors.dart';
import 'package:weider/features/user/data/models/user_form_dto.dart';
import 'package:weider/features/user/presentation/controllers/user_form_cubit/user_form_cubit.dart';

import '../../../../../core/constants/intervals/intervals.dart';

class IntervalSelection extends StatelessWidget {
  const IntervalSelection({super.key});
  @override
  Widget build(BuildContext context) {
    final entries = UnmodifiableListView(
      Intervals.values.map((intervals) {
        return  DropdownMenuEntry<int>(
          label: intervals.label(context.l10n),
          value: intervals.intervalByMonth,
          style: MenuItemButton.styleFrom(
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadiusGeometry.circular(8),
            ),
          ),
        );
      }),
    );

    return BlocSelector<UserFormCubit, UserFormDto, Intervals?>(
      selector: (state) {
        return state.intervals;
      },
      builder: (context, intervalSelection) {
        return DropdownMenu<int>(
          dropdownMenuEntries: entries,
          width: DeviceInfo.screenWidth(context),
          hintText: context.l10n.intervalPlan,
          textStyle: TextStyle(color: AppColors.white),
          enableFilter: true,
          initialSelection:
              (intervalSelection ?? Intervals.month).intervalByMonth,
          onSelected: (intervalValue) {
            context.read<UserFormCubit>().updateInterval(
              Intervals.fromValue(intervalValue??
                intervalSelection?.intervalByMonth,
              ),
            );
          },
          inputDecorationTheme: InputDecorationTheme(
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
            fillColor: AppColors.surface,
            filled: true,
            hintStyle: context.med14.copyWith(color: AppColors.primaryLighter),
          ),
          menuStyle: MenuStyle(
            backgroundColor: WidgetStatePropertyAll(AppColors.surface),
            fixedSize: WidgetStatePropertyAll(
              Size.fromWidth(DeviceInfo.screenWidth(context)) * .88,
            ),
            shape: WidgetStatePropertyAll(
              RoundedRectangleBorder(
                borderRadius: BorderRadiusGeometry.circular(8),
              ),
            ),
            padding: WidgetStatePropertyAll(
              EdgeInsets.symmetric(horizontal: 20),
            ),
          ),
        );
      },
    );
  }
}
