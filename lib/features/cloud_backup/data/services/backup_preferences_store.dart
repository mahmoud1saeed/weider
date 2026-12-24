import 'package:shared_preferences/shared_preferences.dart';
import 'package:weider/features/cloud_backup/domain/entities/backup_preferences.dart';

class BackupPreferencesStore {
  static const String _autoEnabledKey = 'cloud_backup_auto_enabled';
  static const String _includeImagesKey = 'cloud_backup_include_images';
  static const String _lastBackupAtKey = 'cloud_backup_last_at';
  static const String _lastMemberCountKey = 'last_backed_up_member_count';

  Future<BackupPreferences> read() async {
    final prefs = await SharedPreferences.getInstance();
    final rawDate = prefs.getString(_lastBackupAtKey);
    return BackupPreferences(
      autoBackupEnabled: prefs.getBool(_autoEnabledKey) ?? false,
      includeImages: prefs.getBool(_includeImagesKey) ?? true,
      lastBackupAt: rawDate == null ? null : DateTime.tryParse(rawDate),
      lastBackedUpMemberCount: prefs.getInt(_lastMemberCountKey),
    );
  }

  Future<void> setAutoBackupEnabled(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_autoEnabledKey, value);
  }

  Future<void> setIncludeImages(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_includeImagesKey, value);
  }

  Future<void> recordSuccessfulBackup({
    required DateTime timestampUtc,
    required int memberCount,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _lastBackupAtKey,
      timestampUtc.toUtc().toIso8601String(),
    );
    await prefs.setInt(_lastMemberCountKey, memberCount);
  }

  bool isAutoBackupDue(
    BackupPreferences prefs, {
    Duration interval = const Duration(hours: 24),
    DateTime? nowUtc,
  }) {
    final last = prefs.lastBackupAt?.toUtc();
    if (last == null) return true;
    final now = (nowUtc ?? DateTime.now().toUtc()).toUtc();
    return now.difference(last) >= interval;
  }
}
