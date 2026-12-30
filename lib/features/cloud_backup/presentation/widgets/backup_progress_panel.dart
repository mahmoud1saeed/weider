import 'package:flutter/material.dart';
import 'package:weider/core/theme/app_colors.dart';
import 'package:weider/core/theme/app_layout.dart';

class BackupProgressPanel extends StatelessWidget {
  const BackupProgressPanel({
    super.key,
    required this.statusLabel,
    this.progress,
  });

  final String statusLabel;
  final double? progress;

  @override
  Widget build(BuildContext context) {
    final clamped = progress?.clamp(0.0, 1.0);
    final percentText = clamped == null ? null : '${(clamped * 100).round()}%';

    return Container(
      padding: const EdgeInsets.symmetric(
        vertical: AppLayout.md,
        horizontal: AppLayout.lg,
      ),
      decoration: BoxDecoration(
        color: AppColors.primaryOpacity10,
        borderRadius: BorderRadius.circular(AppLayout.radiusMd),
        border: Border.all(color: AppColors.primary),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  statusLabel,
                  style: const TextStyle(
                    color: AppColors.primary,
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (percentText != null) ...[
                const SizedBox(width: AppLayout.sm),
                Text(
                  percentText,
                  style: const TextStyle(
                    color: AppColors.primary,
                    fontWeight: FontWeight.w800,
                    fontSize: 15,
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: AppLayout.sm),
          ClipRRect(
            borderRadius: BorderRadius.circular(AppLayout.radiusSm),
            child: LinearProgressIndicator(
              value: clamped,
              minHeight: 7,
              color: AppColors.primary,
              backgroundColor: AppColors.surfaceBright,
            ),
          ),
        ],
      ),
    );
  }
}
