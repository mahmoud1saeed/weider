import 'package:intl/intl.dart';

// used in `extension_on_date_time.dart`
///* yy-MM-DD 23-12-25
String yearMonthAndDay(DateTime fullDateTime) {
  return DateFormat('yy-MM-dd').format(fullDateTime);

  // return fullDateTime.toString().split(' ')[0].split('-').skip(1).join('-');
  // return fullDateTime.toString().split(' ')[0];
}

///* yyyy-MM-DD 2026-12-23
String fullYearMonthAndDAty(DateTime fullDateTime) {
  return DateFormat('yyyy-MM-dd').format(fullDateTime);

  // return fullDateTime.toString().split(' ')[0].split('-').skip(1).join('-');
  // return fullDateTime.toString().split(' ')[0];
}
