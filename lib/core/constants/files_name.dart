import 'package:weider/core/extension/extension_on_date_time.dart';

class FilesName {
  FilesName._();
  static const String csvUsersFile = 'users.csv';
  static String get zipFile =>
      'users_export_${DateTime.now().toFullYearMonthDay}.zip';

  static const exportFolder = 'export';
  static const importFolder = 'import';

}
