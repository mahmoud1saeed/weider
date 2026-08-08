import 'package:timezone/timezone.dart' as tz;

tz.TZDateTime atTime(DateTime date, int hour) {
  return tz.TZDateTime(tz.local, date.year, date.month, date.day, hour);
}
