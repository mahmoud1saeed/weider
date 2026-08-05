import 'dart:collection';

import 'package:flutter/material.dart';
import 'package:weider/core/extension/localization_on_string.dart';
import 'package:weider/core/extension/text_style_on_context.dart';
import 'package:weider/core/responsive/device_info.dart';
import 'package:weider/core/theme/app_colors.dart';

import '../../../../../core/constants/intervals/intervals.dart';
import '../../../../../core/constants/typedefs/type_defs.dart';


class IntervalSelection extends StatelessWidget {
  const IntervalSelection({
    super.key,
    this.onSelected,
    required this.intervalController,
    this.initSelection = 1,
  });
  final void Function(int?)? onSelected;
  final TextEditingController intervalController;
  final int? initSelection;
  @override
  Widget build(BuildContext context) {
    final entries = UnmodifiableListView(
      Intervals.values.map((intervals) {
        return IntervalS(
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

    return DropdownMenu<int>(
      dropdownMenuEntries: entries,
      controller: intervalController,
      initialSelection: initSelection,
      onSelected: onSelected,

      width: DeviceInfo.screenWidth(context),
      inputDecorationTheme: InputDecorationTheme(
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
        fillColor: AppColors.surface,
        filled: true,
        hintStyle: context.med14.copyWith(color: AppColors.primaryLighter),
      ),
      hintText: context.l10n.intervalPlan,

      textStyle: TextStyle(color: AppColors.white),
      enableFilter: true,

      menuStyle: MenuStyle(
        backgroundColor: WidgetStatePropertyAll(AppColors.surface),

        fixedSize: WidgetStatePropertyAll(
          Size.fromWidth(DeviceInfo.screenWidth(context)) * .88,
        ),
        shape: WidgetStatePropertyAll(
          RoundedRectangleBorder(borderRadius: BorderRadiusGeometry.circular(8)),
        ),

        padding: WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: 20)),
      ),
    );
  }
}
