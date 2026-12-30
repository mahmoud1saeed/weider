import 'dart:async';
import 'dart:io';

import 'package:googleapis/drive/v3.dart' as drive;
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

typedef BackupProgressCallback = void Function(int transferred, int total);

class BackupProgressTracker {
  BackupProgressTracker({
    required this.totalBytes,
    required this.onProgress,
    this.minInterval = const Duration(milliseconds: 150),
    this.minPercentStep = 1,
  });

  final int totalBytes;
  final BackupProgressCallback onProgress;
  final Duration minInterval;
  final int minPercentStep;

  final Stopwatch _stopwatch = Stopwatch()..start();
  int _lastEmittedPercent = -1;
  int _lastElapsedMs = 0;

  void report(int transferred, {bool force = false}) {
    final safeTransferred = transferred < 0 ? 0 : transferred;
    final hasTotal = totalBytes > 0;
    final clamped = hasTotal
        ? (safeTransferred > totalBytes ? totalBytes : safeTransferred)
        : safeTransferred;
    final percent = hasTotal ? ((clamped * 100) ~/ totalBytes) : -1;
    final elapsedMs = _stopwatch.elapsedMilliseconds;

    final isComplete = hasTotal && clamped >= totalBytes;
    final timeElapsed =
        _lastEmittedPercent < 0 ||
        (elapsedMs - _lastElapsedMs) >= minInterval.inMilliseconds;
    final percentAdvanced =
        hasTotal && (percent - _lastEmittedPercent) >= minPercentStep;

    if (!force && !isComplete && !timeElapsed && !percentAdvanced) return;

    _lastElapsedMs = elapsedMs;
    _lastEmittedPercent = percent;
    onProgress(clamped, totalBytes);
  }

  StreamTransformer<List<int>, List<int>> wrapStream() {
    var transferred = 0;
    return StreamTransformer<List<int>, List<int>>.fromHandlers(
      handleData: (chunk, sink) {
        transferred += chunk.length;
        report(transferred);
        sink.add(chunk);
      },
      handleDone: (sink) {
        report(transferred, force: true);
        sink.close();
      },
      handleError: (error, stackTrace, sink) {
        sink.addError(error, stackTrace);
      },
    );
  }
}

class DriveStreamTransfer {
  DriveStreamTransfer._();

  static Stream<List<int>> wrapUploadStream(
    Stream<List<int>> source, {
    required int totalBytes,
    BackupProgressCallback? onProgress,
  }) {
    if (onProgress == null) return source;
    final tracker = BackupProgressTracker(
      totalBytes: totalBytes,
      onProgress: onProgress,
    );
    tracker.report(0, force: true);
    return source.transform(tracker.wrapStream());
  }

  static Future<File> writeMediaToTempFile(
    drive.Media media, {
    int? expectedTotalBytes,
    BackupProgressCallback? onProgress,
  }) async {
    final tempDir = await getTemporaryDirectory();
    final stamp = DateTime.now().millisecondsSinceEpoch;
    final tempFile = File(p.join(tempDir.path, 'weider_restore_$stamp.zip'));
    final sink = tempFile.openWrite();
    final mediaLength = media.length;
    final totalBytes = (mediaLength != null && mediaLength > 0)
        ? mediaLength
        : (expectedTotalBytes ?? 0);
    final tracker = onProgress == null
        ? null
        : BackupProgressTracker(totalBytes: totalBytes, onProgress: onProgress);
    tracker?.report(0, force: true);
    var bytesReceived = 0;
    var closed = false;
    try {
      await for (final chunk in media.stream) {
        sink.add(chunk);
        bytesReceived += chunk.length;
        tracker?.report(bytesReceived);
      }
      await sink.flush();
      await sink.close();
      closed = true;
      tracker?.report(bytesReceived, force: true);
      return tempFile;
    } catch (_) {
      if (!closed) {
        try {
          await sink.close();
        } catch (_) {}
      }
      try {
        if (await tempFile.exists()) await tempFile.delete();
      } catch (_) {}
      rethrow;
    }
  }
}
