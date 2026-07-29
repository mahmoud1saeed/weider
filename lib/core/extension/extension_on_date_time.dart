import 'package:weider/core/utils/date_time_format.dart';

extension ExtensionOnDateTime on DateTime {
  /// number of days to expired
  int get expireDay {
    final now = DateTime.now();

    final today = DateTime(now.year, now.month, now.day);

    final end = DateTime(year, month, day);

    return (end.difference(today).inDays);
  }

  /// calc days between start and end dates
  int totalDays(DateTime endDate) {
    final end = DateTime(endDate.year, endDate.month, endDate.day);

    final start = DateTime(year, month, day);

    return end.difference(start).inDays + 1;
  }



  /// 26-12-23   yy, MM, DD
  String get toYearMonthDay => yearMonthAndDay(this);

  /// 2026-12-23  yyyy-MM-DD
  String get toFullYearMonthDay => fullYearMonthAndDAty(this);

  DateTime get toYYYYMMDDdate => DateTime.parse(toFullYearMonthDay);
}
