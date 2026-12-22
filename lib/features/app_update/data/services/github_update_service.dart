import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:weider/features/app_update/domain/entities/update_check_result.dart';
import 'package:weider/features/app_update/domain/entities/update_info.dart';
import 'package:weider/features/app_update/domain/services/version_comparator.dart';

class GitHubUpdateService {
  GitHubUpdateService({http.Client? client}) : _injectedClient = client;

  static const String lastCheckKey = 'last_update_check_ms';
  static const String skippedVersionKey = 'skipped_update_version';
  static const Duration _checkInterval = Duration(hours: 24);
  static const Duration _requestTimeout = Duration(seconds: 10);
  static const String _releasesFallbackUrl =
      'https://github.com/$kGitHubRepo/releases/latest';

  final http.Client? _injectedClient;

  Future<String> getCurrentVersion() async {
    final packageInfo = await PackageInfo.fromPlatform();
    return normalizeVersion(packageInfo.version);
  }

  Future<void> skipVersion(String version) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(skippedVersionKey, normalizeVersion(version));
  }

  Future<UpdateCheckResult> checkForUpdate({bool silent = false}) async {
    final prefs = await SharedPreferences.getInstance();
    if (silent && _isCheckedRecently(prefs)) {
      return const UpdateCheckSkipped();
    }

    final client = _injectedClient ?? http.Client();
    final shouldCloseClient = _injectedClient == null;

    try {
      final currentVersion = await getCurrentVersion();
      final uri = Uri.parse(
        'https://api.github.com/repos/$kGitHubRepo/releases/latest',
      );
      final response = await client
          .get(uri, headers: const {'Accept': 'application/vnd.github+json'})
          .timeout(_requestTimeout);

      if (response.statusCode != 200) {
        if (silent) return const UpdateCheckSkipped();
        return UpdateCheckError(_httpErrorMessage(response.statusCode));
      }

      final decoded = jsonDecode(response.body);
      if (decoded is! Map<String, dynamic>) {
        if (silent) return const UpdateCheckSkipped();
        return const UpdateCheckError('تعذّر قراءة بيانات التحديث من الخادم.');
      }

      final rawTag = (decoded['tag_name'] as String?) ?? '';
      final remoteVersion = normalizeVersion(rawTag);
      if (remoteVersion.isEmpty) {
        if (silent) return const UpdateCheckSkipped();
        return const UpdateCheckError(
          'لم يتم العثور على رقم إصدار صالح للتحديث.',
        );
      }

      await prefs.setInt(lastCheckKey, DateTime.now().millisecondsSinceEpoch);

      if (!isNewerVersion(remoteVersion, currentVersion)) {
        return UpdateCheckUpToDate(currentVersion);
      }

      final skippedVersion = prefs.getString(skippedVersionKey);
      if (silent && skippedVersion == remoteVersion) {
        return const UpdateCheckSkipped();
      }

      final releasePageUrl =
          _nonEmptyString(decoded['html_url']) ?? _releasesFallbackUrl;
      final apkUrl = _pickApkUrl(decoded['assets']) ?? releasePageUrl;
      final releaseNotes = ((decoded['body'] as String?) ?? '').trim();

      return UpdateCheckAvailable(
        UpdateInfo(
          version: remoteVersion,
          releaseNotes: releaseNotes,
          apkUrl: apkUrl,
          releasePageUrl: releasePageUrl,
        ),
      );
    } on TimeoutException {
      if (silent) return const UpdateCheckSkipped();
      return const UpdateCheckError(
        'انتهت مهلة الاتصال بالخادم. يرجى المحاولة لاحقاً.',
      );
    } on SocketException {
      if (silent) return const UpdateCheckSkipped();
      return const UpdateCheckError(
        'لا يوجد اتصال بالإنترنت. تحقق من الشبكة وحاول مرة أخرى.',
      );
    } on FormatException {
      if (silent) return const UpdateCheckSkipped();
      return const UpdateCheckError('تعذّر تحليل بيانات الإصدار الجديد.');
    } catch (_) {
      if (silent) return const UpdateCheckSkipped();
      return const UpdateCheckError(
        'حدث خطأ غير متوقع أثناء التحقق من التحديثات.',
      );
    } finally {
      if (shouldCloseClient) {
        client.close();
      }
    }
  }

  bool _isCheckedRecently(SharedPreferences prefs) {
    final lastCheckMs = prefs.getInt(lastCheckKey);
    if (lastCheckMs == null) return false;
    final elapsedMs = DateTime.now().millisecondsSinceEpoch - lastCheckMs;
    return elapsedMs >= 0 && elapsedMs < _checkInterval.inMilliseconds;
  }

  String? _pickApkUrl(Object? assets) {
    if (assets is! List) return null;
    for (final asset in assets) {
      if (asset is! Map) continue;
      final name = (asset['name'] as String?)?.toLowerCase() ?? '';
      if (!name.endsWith('.apk')) continue;
      final downloadUrl = _nonEmptyString(asset['browser_download_url']);
      if (downloadUrl != null) return downloadUrl;
    }
    return null;
  }

  String? _nonEmptyString(Object? value) {
    if (value is! String) return null;
    final trimmed = value.trim();
    return trimmed.isEmpty ? null : trimmed;
  }

  String _httpErrorMessage(int statusCode) {
    if (statusCode == 404) {
      return 'لا توجد إصدارات منشورة حالياً.';
    }
    if (statusCode == 403 || statusCode == 429) {
      return 'تم تجاوز حد الطلبات مؤقتاً. يرجى المحاولة بعد قليل.';
    }
    return 'تعذّر التحقق من التحديثات (رمز الخطأ: $statusCode).';
  }
}
