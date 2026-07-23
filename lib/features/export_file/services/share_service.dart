import 'dart:developer';

import 'package:share_plus/share_plus.dart';

class ShareService {
  ///* share zip file on different platforms
  Future<void> shareFile(String zipPath, {String? shareTitle}) async {
    try {
      final params = ShareParams(
        title: shareTitle ?? 'Users Data',
        files: [XFile(zipPath)],
      );
      final result = await SharePlus.instance.share(params);

      if (result.status == ShareResultStatus.success) {
        log('3- ✅ File shared successfully!');
      } else {
        log('⚠️ Sharing canceled or failed');
      }
    } catch (e) {
      log('❌ Error sharing file: $e');
    }
  }
}