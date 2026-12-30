class BackupProgressFormatter {
  BackupProgressFormatter._();

  static const String preparingArchive = 'جاري تجهيز وضغط النسخة...';
  static const String restoringData = 'جاري استعادة البيانات...';

  static const double _bytesPerMb = 1024 * 1024;

  static double? computeRatio(int transferred, int total) {
    if (total <= 0) return null;
    return (transferred / total).clamp(0.0, 1.0);
  }

  static String formatUpload(int transferred, int total) =>
      _formatTransfer('جاري الرفع', transferred, total);

  static String formatDownload(int transferred, int total) =>
      _formatTransfer('جاري التنزيل', transferred, total);

  static String _formatTransfer(String verb, int transferred, int total) {
    final safeTransferred = transferred < 0 ? 0 : transferred;
    if (total <= 0) {
      return '$verb... (${_formatMb(safeTransferred)} MB)';
    }
    final clamped = safeTransferred > total ? total : safeTransferred;
    final percent = ((clamped / total) * 100).round().clamp(0, 100);
    return '$verb... $percent% (${_formatMb(clamped)} / ${_formatMb(total)} MB)';
  }

  static String _formatMb(int bytes) => (bytes / _bytesPerMb).toStringAsFixed(1);
}
