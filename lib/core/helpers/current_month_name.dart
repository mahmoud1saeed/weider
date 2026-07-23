import 'dart:ui';

import 'package:intl/intl.dart';

String currentMonthName(Locale locale) {
  DateFormat monthFormat = DateFormat.MMMM(locale.toLanguageTag());
  final DateTime now = DateTime.now();
  return monthFormat.format(now);
}
