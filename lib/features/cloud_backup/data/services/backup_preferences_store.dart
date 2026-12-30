import 'package:shared_preferences/shared_preferences.dart';
import 'package:weider/features/cloud_backup/domain/entities/backup_preferences.dart';
import 'package:weider/features/cloud_backup/domain/entities/cached_backup_session.dart';

class BackupPreferencesStore {
  static const String _autoEnabledKey = 'cloud_backup_auto_enabled';
  static const String _includeImagesKey = 'cloud_backup_include_images';
  static const String _lastBackupAtKey = 'cloud_backup_last_at';
  static const String _lastMemberCountKey = 'last_backed_up_member_count';
  static const String _cachedAccountEmailKey =
      'cloud_backup_cached_account_email';
  static const String _cachedLastBackupTimeKey =
      'cloud_backup_cached_last_time';
  static const String _cachedLastBackupSizeKey =
      'cloud_backup_cached_last_size';

  CachedBackupSession? _cachedSession;

  CachedBackupSession? readCachedSessionSync() => _cachedSession;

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

  Future<CachedBackupSession> readCachedSession() async {
    final prefs = await SharedPreferences.getInstance();
    final rawTime = prefs.getString(_cachedLastBackupTimeKey);
    final rawEmail = prefs.getString(_cachedAccountEmailKey);
    final session = CachedBackupSession(
      accountEmail: (rawEmail == null || rawEmail.isEmpty) ? null : rawEmail,
      lastBackupTime: rawTime == null ? null : DateTime.tryParse(rawTime),
      lastBackupSizeBytes: prefs.getInt(_cachedLastBackupSizeKey),
    );
    _cachedSession = session;
    return session;
  }

  Future<void> saveCachedAccountEmail(String email) async {
    if (email.isEmpty || _cachedSession?.accountEmail == email) return;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_cachedAccountEmailKey, email);
    _cachedSession = (_cachedSession ?? const CachedBackupSession()).copyWith(
      accountEmail: email,
    );
  }

  Future<void> saveLastBackupMetadata({
    required DateTime timestampUtc,
    required int sizeBytes,
  }) async {
    final utc = timestampUtc.toUtc();
    final current = _cachedSession;
    if (current != null &&
        current.lastBackupTime == utc &&
        current.lastBackupSizeBytes == sizeBytes) {
      return;
    }
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_cachedLastBackupTimeKey, utc.toIso8601String());
    await prefs.setInt(_cachedLastBackupSizeKey, sizeBytes);
    _cachedSession = (current ?? const CachedBackupSession()).copyWith(
      lastBackupTime: utc,
      lastBackupSizeBytes: sizeBytes,
    );
  }

  Future<void> clearCachedSession() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_cachedAccountEmailKey);
    await prefs.remove(_cachedLastBackupTimeKey);
    await prefs.remove(_cachedLastBackupSizeKey);
    _cachedSession = const CachedBackupSession();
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
    int? sizeBytes,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final utc = timestampUtc.toUtc();
    final iso = utc.toIso8601String();
    await prefs.setString(_lastBackupAtKey, iso);
    await prefs.setInt(_lastMemberCountKey, memberCount);
    await prefs.setString(_cachedLastBackupTimeKey, iso);
    if (sizeBytes != null) {
      await prefs.setInt(_cachedLastBackupSizeKey, sizeBytes);
    }
    _cachedSession = (_cachedSession ?? const CachedBackupSession()).copyWith(
      lastBackupTime: utc,
      lastBackupSizeBytes: sizeBytes,
    );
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
