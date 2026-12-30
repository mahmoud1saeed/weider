import 'package:flutter/material.dart';
import 'package:weider/core/managers/legacy_image_compressor.dart';
import 'package:weider/core/theme/app_colors.dart';
import 'package:weider/core/theme/app_layout.dart';

class CompressImagesTile extends StatefulWidget {
  const CompressImagesTile({
    super.key,
    required this.activeImageNamesProvider,
    required this.enabled,
  });

  final Set<String> Function() activeImageNamesProvider;
  final bool enabled;

  @override
  State<CompressImagesTile> createState() => _CompressImagesTileState();
}

class _CompressImagesTileState extends State<CompressImagesTile> {
  bool _isRunning = false;
  int _processed = 0;
  int _total = 0;
  int _savedBytes = 0;
  LegacyCompressionResult? _lastResult;

  Future<void> _runCompression() async {
    if (_isRunning || !widget.enabled) return;
    setState(() {
      _isRunning = true;
      _processed = 0;
      _total = 0;
      _savedBytes = 0;
      _lastResult = null;
    });

    try {
      final result = await LegacyImageCompressor.compressAll(
        activeImageNames: widget.activeImageNamesProvider(),
        onProgress: (processed, total, savedBytes) {
          if (!mounted) return;
          setState(() {
            _processed = processed;
            _total = total;
            _savedBytes = savedBytes;
          });
        },
      );
      if (!mounted) return;
      setState(() {
        _lastResult = result;
        _savedBytes = result.savedBytes;
      });
    } finally {
      if (mounted) {
        setState(() => _isRunning = false);
      }
    }
  }

  String _formatMb(int bytes) => (bytes / (1024 * 1024)).toStringAsFixed(2);

  String _buildSubtitle() {
    if (_isRunning) {
      return 'جارٍ الضغط: $_processed / $_total — تم توفير ${_formatMb(_savedBytes)} MB';
    }
    final result = _lastResult;
    if (result != null) {
      if (result.compressedCount == 0) {
        return result.orphansRemoved > 0
            ? 'لا توجد صور أكبر من 200 KB — حُذفت ${result.orphansRemoved} صورة غير مستخدمة.'
            : 'كل الصور مضغوطة بالفعل (<= 200 KB).';
      }
      return 'تم ضغط ${result.compressedCount} صورة — تم توفير ${_formatMb(result.savedBytes)} MB';
    }
    return 'تقليص الصور الأكبر من 200 KB إلى 800px لتسريع النسخ';
  }

  @override
  Widget build(BuildContext context) {
    final progress = _isRunning && _total > 0 ? _processed / _total : null;
    return Material(
      color: AppColors.surfaceLow,
      borderRadius: BorderRadius.circular(AppLayout.radiusMd),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppLayout.radiusMd),
        onTap: (_isRunning || !widget.enabled) ? null : _runCompression,
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppLayout.radiusMd),
            border: Border.all(color: AppColors.neutralBorder),
          ),
          padding: const EdgeInsets.symmetric(
            horizontal: AppLayout.lg,
            vertical: AppLayout.md,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  const Icon(
                    Icons.compress_rounded,
                    color: AppColors.primary,
                    size: 22,
                  ),
                  const SizedBox(width: AppLayout.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'ضغط الصور القديمة',
                          style: TextStyle(
                            color: AppColors.white,
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          _buildSubtitle(),
                          style: const TextStyle(
                            color: AppColors.lightGray,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (_isRunning)
                    const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: AppColors.primary,
                      ),
                    )
                  else
                    const Icon(
                      Icons.chevron_left_rounded,
                      color: AppColors.lightGray,
                    ),
                ],
              ),
              if (_isRunning) ...[
                const SizedBox(height: AppLayout.sm),
                LinearProgressIndicator(
                  value: progress,
                  color: AppColors.primary,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
