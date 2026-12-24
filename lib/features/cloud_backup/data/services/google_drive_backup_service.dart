import 'dart:typed_data';

import 'package:google_sign_in/google_sign_in.dart';
import 'package:googleapis/drive/v3.dart' as drive;
import 'package:weider/features/cloud_backup/data/services/backup_json_codec.dart';
import 'package:weider/features/cloud_backup/data/services/bearer_auth_client.dart';
import 'package:weider/features/cloud_backup/domain/entities/backup_exception.dart';
import 'package:weider/features/cloud_backup/domain/entities/backup_snapshot.dart';

class GoogleDriveBackupService {
  static const String _serverClientId = String.fromEnvironment(
    'GOOGLE_SERVER_CLIENT_ID',
  );
  static const String _appDataSpace = 'appDataFolder';
  static const String _backupPrefix = 'weider_backup_';
  static const String _listFields =
      'files(id, name, createdTime, size, appProperties)';
  static const int _maxRetainedSnapshots = 5;
  static const List<String> _scopes = <String>[
    drive.DriveApi.driveAppdataScope,
  ];

  bool _initialized = false;
  GoogleSignInAccount? _account;

  GoogleSignInAccount? get currentAccount => _account;
  String? get currentEmail => _account?.email;
  bool get isSignedIn => _account != null;

  Future<void> _ensureInitialized() async {
    if (_initialized) return;
    await GoogleSignIn.instance.initialize(
      serverClientId: _serverClientId.isEmpty ? null : _serverClientId,
    );
    _initialized = true;
  }

  Future<GoogleSignInAccount?> tryRestoreSession() async {
    await _ensureInitialized();
    try {
      final attempt = GoogleSignIn.instance.attemptLightweightAuthentication();
      _account = attempt == null ? null : await attempt;
      return _account;
    } catch (_) {
      return null;
    }
  }

  Future<GoogleSignInAccount> signIn() async {
    await _ensureInitialized();
    try {
      final account = await GoogleSignIn.instance.authenticate();
      await account.authorizationClient.authorizeScopes(_scopes);
      _account = account;
      return account;
    } on GoogleSignInException catch (e) {
      if (e.code == GoogleSignInExceptionCode.canceled) {
        throw const BackupException('تم إلغاء تسجيل الدخول بحساب Google.');
      }
      throw BackupException('تعذّر تسجيل الدخول بحساب Google.', cause: e);
    } catch (e) {
      throw BackupException('تعذّر تسجيل الدخول بحساب Google.', cause: e);
    }
  }

  Future<void> signOut() async {
    await _ensureInitialized();
    await GoogleSignIn.instance.signOut();
    _account = null;
  }

  Future<List<BackupSnapshot>> listSnapshots({bool interactive = false}) async {
    return _withDriveApi(interactive: interactive, (api) async {
      final response = await api.files.list(
        spaces: _appDataSpace,
        q: "name contains '$_backupPrefix' and trashed = false",
        orderBy: 'createdTime desc',
        pageSize: 20,
        $fields: _listFields,
      );
      final files = response.files ?? const <drive.File>[];
      return files
          .where((file) => file.id != null)
          .map(_mapToSnapshot)
          .toList(growable: false);
    });
  }

  Future<BackupSnapshot> uploadBackup(
    Uint8List zipBytes,
    int memberCount, {
    String? fileName,
    bool interactive = true,
  }) async {
    return _withDriveApi(interactive: interactive, (api) async {
      final targetName =
          fileName ??
          '$_backupPrefix${DateTime.now().toUtc().millisecondsSinceEpoch}.zip';
      final metadata = drive.File(
        name: targetName,
        parents: const <String>[_appDataSpace],
        appProperties: <String, String>{
          'memberCount': memberCount.toString(),
          'schemaVersion': BackupJsonCodec.currentSchemaVersion.toString(),
        },
      );
      final media = drive.Media(
        Stream<List<int>>.value(zipBytes),
        zipBytes.length,
        contentType: 'application/zip',
      );
      final created = await api.files.create(
        metadata,
        uploadMedia: media,
        $fields: 'id, name, createdTime, size, appProperties',
      );
      await _pruneOldSnapshots(api);
      return _mapToSnapshot(created);
    });
  }

  Future<Uint8List> downloadBackup(String fileId) async {
    return _withDriveApi(interactive: true, (api) async {
      final response = await api.files.get(
        fileId,
        downloadOptions: drive.DownloadOptions.fullMedia,
      );
      if (response is! drive.Media) {
        throw const BackupException(
          'تعذّر تحميل محتوى النسخة من Google Drive.',
        );
      }
      final builder = BytesBuilder(copy: false);
      await for (final chunk in response.stream) {
        builder.add(chunk);
      }
      return builder.takeBytes();
    });
  }

  Future<bool> hasSilentAuthorization() async {
    final account = _account;
    if (account == null) return false;
    final auth = await account.authorizationClient.authorizationForScopes(
      _scopes,
    );
    return auth != null;
  }

  Future<T> _withDriveApi<T>(
    Future<T> Function(drive.DriveApi api) action, {
    required bool interactive,
  }) async {
    final account = _account;
    if (account == null) {
      throw const BackupException('يرجى تسجيل الدخول بحساب Google أولاً.');
    }
    var auth = await account.authorizationClient.authorizationForScopes(
      _scopes,
    );
    if (auth == null && interactive) {
      auth = await account.authorizationClient.authorizeScopes(_scopes);
    }
    if (auth == null) {
      throw const BackupException('صلاحية الوصول إلى Google Drive غير مفعّلة.');
    }

    final client = BearerAuthClient(auth.accessToken);
    try {
      return await action(drive.DriveApi(client));
    } on BackupException {
      rethrow;
    } catch (e) {
      throw BackupException('حدث خطأ أثناء الاتصال بـ Google Drive.', cause: e);
    } finally {
      client.close();
    }
  }

  Future<void> _pruneOldSnapshots(drive.DriveApi api) async {
    final response = await api.files.list(
      spaces: _appDataSpace,
      q: "name contains '$_backupPrefix' and trashed = false",
      orderBy: 'createdTime desc',
      pageSize: 50,
      $fields: 'files(id, createdTime)',
    );
    final files = response.files ?? const <drive.File>[];
    if (files.length <= _maxRetainedSnapshots) return;

    for (final oldFile in files.skip(_maxRetainedSnapshots)) {
      final id = oldFile.id;
      if (id == null) continue;
      try {
        await api.files.delete(id);
      } catch (_) {
        // Keep newest snapshots; ignore individual cleanup errors.
      }
    }
  }

  BackupSnapshot _mapToSnapshot(drive.File file) {
    final props = file.appProperties ?? const <String, String>{};
    return BackupSnapshot(
      id: file.id ?? '',
      name: file.name ?? '',
      createdAt: file.createdTime?.toLocal() ?? DateTime.now(),
      sizeBytes: int.tryParse(file.size ?? '') ?? 0,
      memberCount: int.tryParse(props['memberCount'] ?? '') ?? 0,
      schemaVersion: int.tryParse(props['schemaVersion'] ?? '') ?? 0,
    );
  }
}
