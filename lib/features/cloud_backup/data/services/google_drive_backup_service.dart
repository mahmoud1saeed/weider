import 'dart:io';
import 'dart:typed_data';

import 'package:google_sign_in/google_sign_in.dart';
import 'package:googleapis/drive/v3.dart' as drive;
import 'package:weider/features/cloud_backup/data/services/backup_json_codec.dart';
import 'package:weider/features/cloud_backup/data/services/drive_stream_transfer.dart';
import 'package:weider/features/cloud_backup/data/services/google_drive_auth_helper.dart';
import 'package:weider/features/cloud_backup/domain/entities/backup_exception.dart';
import 'package:weider/features/cloud_backup/domain/entities/backup_snapshot.dart';

class GoogleDriveBackupService {
  GoogleDriveBackupService({GoogleDriveAuthHelper? authHelper})
    : _auth = authHelper ?? GoogleDriveAuthHelper();

  static const String canonicalBackupFileName = 'weider_backup.zip';
  static const String _appDataSpace = 'appDataFolder';
  static const String _legacyBackupPrefix = 'weider_backup_';
  static const String _backupQuery =
      "(name = '$canonicalBackupFileName' or name contains '$_legacyBackupPrefix') and trashed = false";
  static const String _fileFields =
      'id, name, createdTime, modifiedTime, size, appProperties';
  static const String _listFields = 'files($_fileFields)';

  final GoogleDriveAuthHelper _auth;

  GoogleSignInAccount? get currentAccount => _auth.currentAccount;
  String? get currentEmail => _auth.currentEmail;
  bool get isSignedIn => _auth.isSignedIn;

  Future<SessionRestoreResult> tryRestoreSessionResult() =>
      _auth.tryRestoreSessionResult();
  Future<GoogleSignInAccount?> tryRestoreSession() => _auth.tryRestoreSession();
  Future<GoogleSignInAccount> signIn() => _auth.signIn();
  Future<void> signOut() => _auth.signOut();
  Future<bool> hasSilentAuthorization() => _auth.hasSilentAuthorization();

  Future<List<BackupSnapshot>> listSnapshots({bool interactive = false}) {
    return _auth.withDriveApi(interactive: interactive, (api) async {
      final files = await _listExistingBackupFiles(api);
      return files
          .where((file) => file.id != null)
          .map(_mapToSnapshot)
          .toList(growable: false);
    });
  }

  Future<BackupSnapshot> uploadBackup(
    File zipFile,
    int memberCount, {
    bool interactive = true,
    BackupProgressCallback? onProgress,
  }) {
    return _auth.withDriveApi(interactive: interactive, (api) async {
      final existingFiles = await _listExistingBackupFiles(api);
      final target = _pickCanonicalOrNewest(existingFiles);
      final fileLength = await zipFile.length();
      final uploadStream = DriveStreamTransfer.wrapUploadStream(
        zipFile.openRead(),
        totalBytes: fileLength,
        onProgress: onProgress,
      );
      final media = drive.Media(
        uploadStream,
        fileLength,
        contentType: 'application/zip',
      );
      final metadata = drive.File(
        name: canonicalBackupFileName,
        appProperties: <String, String>{
          'memberCount': memberCount.toString(),
          'schemaVersion': BackupJsonCodec.currentSchemaVersion.toString(),
        },
      );

      final drive.File saved;
      if (target?.id != null) {
        saved = await api.files.update(
          metadata,
          target!.id!,
          uploadMedia: media,
          uploadOptions: drive.ResumableUploadOptions(),
          $fields: _fileFields,
        );
      } else {
        metadata.parents = const <String>[_appDataSpace];
        saved = await api.files.create(
          metadata,
          uploadMedia: media,
          uploadOptions: drive.ResumableUploadOptions(),
          $fields: _fileFields,
        );
      }

      await _deleteOtherBackups(api, existingFiles, keepId: saved.id);
      return _mapToSnapshot(saved);
    });
  }

  Future<File> downloadBackupToFile(
    String fileId, {
    int? expectedTotalBytes,
    BackupProgressCallback? onProgress,
  }) {
    return _auth.withDriveApi(interactive: true, (api) async {
      final response = await api.files.get(
        fileId,
        downloadOptions: drive.DownloadOptions.fullMedia,
      );
      if (response is! drive.Media) {
        throw const BackupException(
          'تعذّر تحميل محتوى النسخة من Google Drive.',
        );
      }
      return DriveStreamTransfer.writeMediaToTempFile(
        response,
        expectedTotalBytes: expectedTotalBytes,
        onProgress: onProgress,
      );
    });
  }

  Future<Uint8List> downloadBackup(
    String fileId, {
    int? expectedTotalBytes,
    BackupProgressCallback? onProgress,
  }) async {
    final file = await downloadBackupToFile(
      fileId,
      expectedTotalBytes: expectedTotalBytes,
      onProgress: onProgress,
    );
    try {
      return await file.readAsBytes();
    } finally {
      try {
        if (await file.exists()) await file.delete();
      } catch (_) {}
    }
  }

  Future<List<drive.File>> _listExistingBackupFiles(drive.DriveApi api) async {
    final response = await api.files.list(
      spaces: _appDataSpace,
      q: _backupQuery,
      orderBy: 'modifiedTime desc',
      pageSize: 50,
      $fields: _listFields,
    );
    return response.files ?? const <drive.File>[];
  }

  drive.File? _pickCanonicalOrNewest(List<drive.File> files) {
    for (final file in files) {
      if (file.name == canonicalBackupFileName && file.id != null) return file;
    }
    for (final file in files) {
      if (file.id != null) return file;
    }
    return null;
  }

  Future<void> _deleteOtherBackups(
    drive.DriveApi api,
    List<drive.File> existingFiles, {
    required String? keepId,
  }) async {
    for (final file in existingFiles) {
      final id = file.id;
      if (id == null || id == keepId) continue;
      try {
        await api.files.delete(id);
      } catch (_) {
        // Keep the updated canonical backup; ignore individual cleanup errors.
      }
    }
  }

  BackupSnapshot _mapToSnapshot(drive.File file) {
    final props = file.appProperties ?? const <String, String>{};
    return BackupSnapshot(
      id: file.id ?? '',
      name: file.name ?? '',
      createdAt:
          (file.modifiedTime ?? file.createdTime)?.toLocal() ?? DateTime.now(),
      sizeBytes: int.tryParse(file.size ?? '') ?? 0,
      memberCount: int.tryParse(props['memberCount'] ?? '') ?? 0,
      schemaVersion: int.tryParse(props['schemaVersion'] ?? '') ?? 0,
    );
  }
}
