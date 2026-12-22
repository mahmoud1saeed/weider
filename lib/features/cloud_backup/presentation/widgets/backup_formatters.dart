import 'package:intl/intl.dart';

class BackupFormatters {
  BackupFormatters._();

  static final DateFormat _dateTimeFormat = DateFormat('yyyy/MM/dd - hh:mm a');

  static String formatDateTime(DateTime? dateTime) {
    if (dateTime == null) return 'لم يتم النسخ بعد';
    return _dateTimeFormat.format(dateTime.toLocal());
  }

  static String formatSize(int bytes) {
    if (bytes <= 0) return '0 ك.ب';
    const kb = 1024.0;
    const mb = kb * 1024.0;
    if (bytes >= mb) {
      return '${(bytes / mb).toStringAsFixed(1)} م.ب';
    }
    return '${(bytes / kb).toStringAsFixed(1)} ك.ب';
  }
}
