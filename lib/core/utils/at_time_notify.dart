import 'package:timezone/timezone.dart' as tz;

tz.TZDateTime atTime(DateTime date, int hour, [int minute = 0]) {
  return tz.TZDateTime(tz.local, date.year, date.month, date.day, hour, minute);
}

tz.TZDateTime nextDailyOccurrence(int hour, int minute, {tz.TZDateTime? now}) {
  final current = now ?? tz.TZDateTime.now(tz.local);
  var scheduled = tz.TZDateTime(
    tz.local,
    current.year,
    current.month,
    current.day,
    hour,
    minute,
  );
  if (!scheduled.isAfter(current)) {
    scheduled = scheduled.add(const Duration(days: 1));
  }
  return scheduled;
}
