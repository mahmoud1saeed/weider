import 'dart:developer';
import 'dart:io';

import 'package:share_plus/share_plus.dart';
import 'package:weider/core/helpers/app_logger.dart';

class ShareService {
  ///* share zip file on different platforms
  Future<bool?> shareFile(String zipPath, {String? shareTitle}) async {
    try {
      final params = ShareParams(
        title: shareTitle ?? 'Users Data',
        files: [XFile(zipPath)],
        downloadFallbackEnabled: true,
      );

      final result = await SharePlus.instance.share(params);

      File(zipPath).delete();
      AppLogger.log(
        message: "Remove zip file successfully",
        action: LogAction.success,
      );

      if (result.status == ShareResultStatus.success) {
        log('3- ✅ File shared successfully!');
        return true;
      } else {
        log('⚠️ Sharing canceled or failed');
      }
    } catch (e) {
      log('❌ Error sharing file: $e');
    }
        return false;
  }
}
