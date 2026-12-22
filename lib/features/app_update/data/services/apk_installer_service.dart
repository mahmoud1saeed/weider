import 'dart:async';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:open_filex/open_filex.dart';
import 'package:path_provider/path_provider.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:weider/features/app_update/domain/entities/update_info.dart';

enum ApkInstallResult { opened, launchedExternal }

class ApkInstallException implements Exception {
  const ApkInstallException(this.message);

  final String message;

  @override
  String toString() => message;
}

class ApkInstallerService {
  ApkInstallerService({http.Client? client}) : _injectedClient = client;

  static const String _apkMimeType = 'application/vnd.android.package-archive';

  final http.Client? _injectedClient;

  Future<void> cleanStaleApks() async {
    try {
      final tempDir = await getTemporaryDirectory();
      if (!tempDir.existsSync()) return;
      await for (final entity in tempDir.list()) {
        if (entity is File && entity.path.toLowerCase().endsWith('.apk')) {
          try {
            await entity.delete();
          } catch (_) {
            // Ignore individual stale file deletion failures.
          }
        }
      }
    } catch (_) {
      // Ignore temp directory listing failures.
    }
  }

  Future<ApkInstallResult> downloadAndInstall({
    required UpdateInfo updateInfo,
    required void Function(double progress) onProgress,
    void Function()? onInstalling,
  }) async {
    final apkUri = Uri.tryParse(updateInfo.apkUrl);
    if (apkUri == null) {
      throw const ApkInstallException('رابط التحديث غير صالح.');
    }

    if (!apkUri.path.toLowerCase().endsWith('.apk')) {
      return _openExternal(apkUri);
    }

    await cleanStaleApks();

    final tempDir = await getTemporaryDirectory();
    final safeVersion = updateInfo.version.replaceAll(
      RegExp(r'[^a-zA-Z0-9._-]'),
      '_',
    );
    final filePath =
        '${tempDir.path}${Platform.pathSeparator}weider-$safeVersion.apk';
    final file = File(filePath);

    final client = _injectedClient ?? http.Client();
    final shouldCloseClient = _injectedClient == null;
    IOSink? sink;

    try {
      final request = http.Request('GET', apkUri);
      final response = await client.send(request);

      if (response.statusCode != 200) {
        throw ApkInstallException(
          'تعذّر تحميل ملف التحديث (رمز الخطأ: ${response.statusCode}).',
        );
      }

      final totalBytes = response.contentLength ?? 0;
      var receivedBytes = 0;
      sink = file.openWrite();

      await for (final chunk in response.stream) {
        sink.add(chunk);
        receivedBytes += chunk.length;
        if (totalBytes > 0) {
          onProgress((receivedBytes / totalBytes).clamp(0.0, 1.0));
        } else {
          onProgress(0.0);
        }
      }

      await sink.flush();
      await sink.close();
      sink = null;
      onProgress(1.0);
    } on ApkInstallException {
      await _cleanupFailedDownload(sink, file);
      rethrow;
    } on SocketException {
      await _cleanupFailedDownload(sink, file);
      throw const ApkInstallException(
        'انقطع الاتصال بالإنترنت أثناء تحميل التحديث.',
      );
    } catch (_) {
      await _cleanupFailedDownload(sink, file);
      throw const ApkInstallException('تعذّر تحميل ملف التحديث. حاول لاحقاً.');
    } finally {
      if (shouldCloseClient) {
        client.close();
      }
    }

    onInstalling?.call();
    final openResult = await OpenFilex.open(filePath, type: _apkMimeType);
    if (openResult.type == ResultType.done) {
      return ApkInstallResult.opened;
    }

    return _openExternal(apkUri);
  }

  Future<ApkInstallResult> _openExternal(Uri uri) async {
    final launched = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!launched) {
      throw const ApkInstallException('تعذّر فتح رابط التحديث في المتصفح.');
    }
    return ApkInstallResult.launchedExternal;
  }

  Future<void> _cleanupFailedDownload(IOSink? sink, File file) async {
    try {
      await sink?.close();
    } catch (_) {}
    try {
      if (file.existsSync()) {
        await file.delete();
      }
    } catch (_) {}
  }
}
