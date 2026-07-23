import 'package:weider/core/constants/intervals/intervals.dart';


DateTime _addMonths(DateTime date, int months) {
  final targetMonth = date.month + months;

  final lastDayOfTargetMonth = DateTime(date.year, targetMonth + 1, 0).day;

  return DateTime(
    date.year,
    targetMonth,
    date.day.clamp(1, lastDayOfTargetMonth),
  );
}

DateTime endDateCalc(DateTime startDate, Intervals intervalTime){
      return switch (intervalTime) {
      Intervals.month => _addMonths(startDate, 1),
      Intervals.threeMonth => _addMonths(startDate, 3),
      Intervals.sixMonth => _addMonths(startDate,6 ),
      Intervals.year => _addMonths(startDate, 12),
    };
}