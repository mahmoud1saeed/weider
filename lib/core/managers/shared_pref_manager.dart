import 'package:shared_preferences/shared_preferences.dart';

enum SharedPrefKeys { imageName, migrationV1 }

class SharedPrefManager {
  SharedPrefManager._();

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
}
