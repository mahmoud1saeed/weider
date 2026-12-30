import 'dart:convert';
import 'dart:io';

import 'package:archive/archive.dart';
import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:weider/core/constants/typedefs/type_defs.dart';
import 'package:weider/core/dtos/zip_data.dart';
import 'package:weider/features/cloud_backup/data/services/backup_image_helper.dart';
import 'package:weider/features/cloud_backup/data/services/backup_json_codec.dart';
import 'package:weider/features/cloud_backup/data/services/google_drive_backup_service.dart';
import 'package:weider/features/cloud_backup/domain/entities/backup_archive.dart';
import 'package:weider/features/cloud_backup/domain/entities/backup_exception.dart';
import 'package:weider/features/notifications/data/models/notification_log_model.dart';
import 'package:weider/features/sharing_file/services/zip_service.dart';
import 'package:weider/features/user/data/models/user_model/user_model.dart';

class BackupArchiveService {
  BackupArchiveService({
    required UserBox userBox,
    required NotificationLogBox notificationLogBox,
  }) : _userBox = userBox,
       _notificationLogBox = notificationLogBox;

  final UserBox _userBox;
  final NotificationLogBox _notificationLogBox;

  int countActiveMembers() {
    return _userBox.values.where((user) => !user.isDeleted).length;
  }

  Set<String> collectActiveImageNames() {
    return BackupImageHelper.collectReferencedImageNames(_userBox.values);
  }

  Future<void> deleteTempFile(File? file) async {
    if (file == null) return;
    try {
      if (await file.exists()) await file.delete();
    } catch (_) {}
  }

  Future<BackupArchive> export({bool includeImages = true}) async {
    final nowUtc = DateTime.now().toUtc();
    final usersMap = _userBox.toMap();
    final notificationsMap = _notificationLogBox.toMap();
    final activeCount = usersMap.values.where((u) => !u.isDeleted).length;

    final jsonString = BackupJsonCodec.encode(
      users: usersMap,
      notifications: notificationsMap,
      exportedAtUtc: nowUtc,
      memberCount: activeCount,
    );

    final tempDir = await getTemporaryDirectory();
    final stamp = nowUtc.millisecondsSinceEpoch;
    final stagingDir = Directory(
      p.join(tempDir.path, 'weider_backup_stage_$stamp'),
    );
    await stagingDir.create(recursive: true);

    final zipFile = File(p.join(tempDir.path, 'weider_backup_$stamp.zip'));
    try {
      final manifestFile = File(
        p.join(stagingDir.path, BackupJsonCodec.manifestFileName),
      );
      await manifestFile.writeAsBytes(utf8.encode(jsonString), flush: true);

      final imagesDir = await BackupImageHelper.resolveImagesDirectory();
      final allowedImages = includeImages
          ? BackupImageHelper.collectReferencedImageNames(usersMap.values)
          : const <String>{};

      await compute(
        ZipService.createZip,
        ZipData(
          zipPath: zipFile.path,
          sourceDirectory: stagingDir,
          imagesDirectory: imagesDir,
          allowedImageNames: allowedImages,
        ),
      );

      return BackupArchive(
        fileName: GoogleDriveBackupService.canonicalBackupFileName,
        zipFile: zipFile,
        memberCount: activeCount,
        schemaVersion: BackupJsonCodec.currentSchemaVersion,
        exportedAtUtc: nowUtc,
      );
    } catch (_) {
      await deleteTempFile(zipFile);
      rethrow;
    } finally {
      try {
        if (await stagingDir.exists()) await stagingDir.delete(recursive: true);
      } catch (_) {}
    }
  }

  Future<int> restore(Uint8List zipBytes) async {
    final Archive archive;
    try {
      archive = ZipDecoder().decodeBytes(zipBytes);
    } catch (e) {
      throw BackupException('تعذّر فك ضغط النسخة الاحتياطية.', cause: e);
    }

    final manifest = archive.findFile(BackupJsonCodec.manifestFileName);
    if (manifest == null) {
      throw const BackupException(
        'ملف backup.json غير موجود داخل النسخة الاحتياطية.',
      );
    }

    final manifestJson = utf8.decode(manifest.content as List<int>);
    final payload = BackupJsonCodec.decode(manifestJson);

    final previousUsers = Map<dynamic, UserModel>.from(_userBox.toMap());
    final previousNotifications = Map<dynamic, NotificationLogModel>.from(
      _notificationLogBox.toMap(),
    );
    final safetyArchive = await export(includeImages: true);

    try {
      final imagesDir = await BackupImageHelper.resolveImagesDirectory();
      final extracted = await BackupImageHelper.extractImages(
        archive,
        imagesDir,
      );
      final restoredUsers = BackupImageHelper.rebindImagePaths(
        payload.users,
        imagesDir,
        extracted,
      );

      await _userBox.clear();
      await _notificationLogBox.clear();
      if (restoredUsers.isNotEmpty) {
        await _userBox.putAll(restoredUsers);
      }
      if (payload.notifications.isNotEmpty) {
        await _notificationLogBox.putAll(payload.notifications);
      }

      await deleteTempFile(safetyArchive.zipFile);
      return restoredUsers.values.where((u) => !u.isDeleted).length;
    } catch (e) {
      await _rollbackBoxes(previousUsers, previousNotifications);
      if (e is BackupException) rethrow;
      throw BackupException('فشلت استعادة البيانات المحلية.', cause: e);
    }
  }

  Future<void> _rollbackBoxes(
    Map<dynamic, UserModel> previousUsers,
    Map<dynamic, NotificationLogModel> previousNotifications,
  ) async {
    try {
      await _userBox.clear();
      await _userBox.putAll(previousUsers);
      await _notificationLogBox.clear();
      await _notificationLogBox.putAll(previousNotifications);
    } catch (_) {
      // Safety zip remains in temp directory if rollback fails.
    }
  }
}
