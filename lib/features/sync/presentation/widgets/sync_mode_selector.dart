import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:weider/core/extension/localization_on_string.dart';
import 'package:weider/core/extension/text_style_on_context.dart';
import 'package:weider/core/extension/with_color_on_text_style.dart';
import 'package:weider/core/theme/app_colors.dart';
import 'package:weider/core/theme/app_layout.dart';

class SyncModeSelector extends StatelessWidget {
  final VoidCallback onAdvertise;
  final VoidCallback onDiscover;

  const SyncModeSelector({
    super.key,
    required this.onAdvertise,
    required this.onDiscover,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          context.l10n.nearbySyncSubtitle,
          style: context.med14.withColor(AppColors.primaryLighter),
        ),
        const Gap(AppLayout.xl),
        _SyncOptionCard(
          icon: Icons.wifi_tethering_rounded,
          title: context.l10n.waitForNearbyDevice,
          subtitle: context.l10n.waitForNearbyDeviceDesc,
          onTap: onAdvertise,
        ),
        const Gap(AppLayout.md),
        _SyncOptionCard(
          icon: Icons.radar_rounded,
          title: context.l10n.searchForNearbyDevice,
          subtitle: context.l10n.searchForNearbyDeviceDesc,
          onTap: onDiscover,
        ),
      ],
    );
  }
}

class _SyncOptionCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _SyncOptionCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surfaceLow,
      borderRadius: BorderRadius.circular(AppLayout.radiusLg),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppLayout.radiusLg),
        child: Container(
          padding: const EdgeInsets.all(AppLayout.lg),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppLayout.radiusLg),
            border: Border.all(color: AppColors.neutralBorder),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(AppLayout.md),
                decoration: BoxDecoration(
                  color: AppColors.primaryOpacity10,
                  borderRadius: BorderRadius.circular(AppLayout.radiusMd),
                ),
                child: Icon(icon, color: AppColors.primary, size: 28),
              ),
              const Gap(AppLayout.lg),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: context.semiB16.withColor(AppColors.white),
                    ),
                    const Gap(AppLayout.xs),
                    Text(
                      subtitle,
                      style: context.reg12.withColor(AppColors.primaryLighter),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.chevron_right_rounded,
                color: AppColors.primaryLighter,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
