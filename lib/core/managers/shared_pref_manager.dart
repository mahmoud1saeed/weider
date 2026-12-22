import 'package:shared_preferences/shared_preferences.dart';

enum SharedPrefKeys {
  imageName,
  migrationV1,
  reminderHour,
  reminderMinute,
  dailySummaryEnabled,
}

class SharedPrefManager {
  SharedPrefManager._();

  static const int defaultReminderHour = 9;
  static const int defaultReminderMinute = 0;

  static Future<bool> storedImageName({required String imageName}) async {
    SharedPreferences sharedPrefs = await SharedPreferences.getInstance();
    return sharedPrefs.setString(SharedPrefKeys.imageName.name, imageName);
  }

  static Future<String?> getImageName() async {
    SharedPreferences sharedPrefs = await SharedPreferences.getInstance();
    return sharedPrefs.getString(SharedPrefKeys.imageName.name);
  }

  static Future<bool?> getMigrationV1() async {
    SharedPreferences sharedPrefs = await SharedPreferences.getInstance();
    return sharedPrefs.getBool(SharedPrefKeys.migrationV1.name);
  }

  static Future<void> setMigrationV1(bool val) async {
    SharedPreferences sharedPrefs = await SharedPreferences.getInstance();
    await sharedPrefs.setBool(SharedPrefKeys.migrationV1.name, val);
  }

  static Future<({int hour, int minute})> getReminderTime() async {
    final sharedPrefs = await SharedPreferences.getInstance();
    final hour =
        sharedPrefs.getInt(SharedPrefKeys.reminderHour.name) ??
        defaultReminderHour;
    final minute =
        sharedPrefs.getInt(SharedPrefKeys.reminderMinute.name) ??
        defaultReminderMinute;
    return (hour: hour.clamp(0, 23), minute: minute.clamp(0, 59));
  }

  static Future<void> setReminderTime({
    required int hour,
    required int minute,
  }) async {
    final sharedPrefs = await SharedPreferences.getInstance();
    await Future.wait([
      sharedPrefs.setInt(SharedPrefKeys.reminderHour.name, hour.clamp(0, 23)),
      sharedPrefs.setInt(
        SharedPrefKeys.reminderMinute.name,
        minute.clamp(0, 59),
      ),
    ]);
  }

  static Future<bool> getDailySummaryEnabled() async {
    final sharedPrefs = await SharedPreferences.getInstance();
    return sharedPrefs.getBool(SharedPrefKeys.dailySummaryEnabled.name) ?? true;
  }

  static Future<void> setDailySummaryEnabled(bool enabled) async {
    final sharedPrefs = await SharedPreferences.getInstance();
    await sharedPrefs.setBool(SharedPrefKeys.dailySummaryEnabled.name, enabled);
  }
}
