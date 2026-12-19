import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:weider/core/extension/localization_on_string.dart';
import 'package:weider/core/extension/text_style_on_context.dart';
import 'package:weider/core/extension/with_color_on_text_style.dart';
import 'package:weider/core/theme/app_colors.dart';
import 'package:weider/core/theme/app_layout.dart';
import 'package:weider/features/sync/domain/repositories/nearby_transport.dart';

Future<void> showSyncPinDialog({
  required BuildContext context,
  required ConnectionInitiatedEvent info,
  required VoidCallback onAccept,
  required VoidCallback onReject,
}) {
  return showDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (dialogContext) => SyncPinDialog(
      info: info,
      onReject: () {
        Navigator.of(dialogContext).pop();
        onReject();
      },
      onAccept: () {
        Navigator.of(dialogContext).pop();
        onAccept();
      },
    ),
  );
}

class SyncPinDialog extends StatelessWidget {
  final ConnectionInitiatedEvent info;
  final VoidCallback onAccept;
  final VoidCallback onReject;

  const SyncPinDialog({
    super.key,
    required this.info,
    required this.onAccept,
    required this.onReject,
  });

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: AppColors.surfaceLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppLayout.radiusLg),
        side: const BorderSide(color: AppColors.neutralBorder),
      ),
      title: Text(
        context.l10n.verifyConnectionPin,
        style: context.semiB18.withColor(AppColors.white),
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            context.l10n.verifyConnectionPinDesc(info.endpointName),
            style: context.med14.withColor(AppColors.primaryLighter),
          ),
          const Gap(AppLayout.lg),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppLayout.xl,
              vertical: AppLayout.md,
            ),
            decoration: BoxDecoration(
              color: AppColors.surfaceVariant,
              borderRadius: BorderRadius.circular(AppLayout.radiusMd),
              border: Border.all(color: AppColors.primary),
            ),
            child: Text(
              info.authenticationDigits,
              style: context.b32.withColor(AppColors.primary),
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: onReject,
          child: Text(
            context.l10n.reject,
            style: context.semiB14.withColor(AppColors.errorLight),
          ),
        ),
        ElevatedButton(
          onPressed: onAccept,
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primary,
            foregroundColor: AppColors.primaryDark,
          ),
          child: Text(
            context.l10n.accept,
            style: context.semiB14.withColor(AppColors.primaryDark),
          ),
        ),
      ],
    );
  }
}
