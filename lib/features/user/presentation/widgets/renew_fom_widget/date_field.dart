import 'package:flutter/material.dart';
import 'package:weider/core/extension/extension_on_date_time.dart';
import 'package:weider/core/extension/localization_on_string.dart';

import '../../../../../core/theme/app_colors.dart';

class DateField extends StatefulWidget {
  const DateField({
    super.key,
    required this.selectedDate,
    required this.initDateTime,
  });

  final DateTime initDateTime;
  final ValueChanged<DateTime> selectedDate;
  @override
  State<DateField> createState() => _DateFieldState();
}

class _DateFieldState extends State<DateField> {
  DateTime? selectedDay;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 58,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.primaryOpacity20),
        color: AppColors.surfaceLowest,
      ),
      child: InkWell(
        onTap: () async {
          selectedDay = await showDatePicker(
            context: context,
            firstDate: DateTime(
              widget.initDateTime.year,
              widget.initDateTime.month,
              1,
            ),
            lastDate: widget.initDateTime.add(Duration(days: 365)),
            initialDate: widget.initDateTime,
            currentDate: widget.initDateTime,
            barrierColor: Colors.transparent,
            confirmText: context.l10n.save,
            builder: (context, child) => Theme(
              data: Theme.of(context).copyWith(
                colorScheme: ColorScheme.dark(
                  primary: AppColors.primary, // selectd color
                  onPrimary: AppColors.surface, // day text color selected
                  surface: AppColors.surfaceBright, // calender background
                  onSurface: Colors.white, // text color
                ),

                dialogTheme: DialogThemeData(
                  backgroundColor: AppColors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
              ),
              child: child!,
            ),
          );

          widget.selectedDate(selectedDay ?? widget.initDateTime);
        },
        child: Row(
          children: [
            Expanded(
              child: Text(
                (selectedDay ?? widget.initDateTime).toFullYearMonthDay,
                style: TextStyle(color: AppColors.white, fontSize: 18),
              ),
            ),
            Icon(Icons.calendar_month_outlined, color: AppColors.gray),
          ],
        ),
      ),
    );
  }
}
