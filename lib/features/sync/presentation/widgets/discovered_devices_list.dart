import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:weider/core/extension/localization_on_string.dart';
import 'package:weider/core/extension/text_style_on_context.dart';
import 'package:weider/core/extension/with_color_on_text_style.dart';
import 'package:weider/core/theme/app_colors.dart';
import 'package:weider/core/theme/app_layout.dart';
import 'package:weider/features/sync/domain/repositories/nearby_transport.dart';

class DiscoveredDevicesList extends StatelessWidget {
  final List<DiscoveredEndpoint> endpoints;
  final ValueChanged<DiscoveredEndpoint>? onSelect;
  final VoidCallback? onStop;
  final bool showHeader;

  const DiscoveredDevicesList({
    super.key,
    required this.endpoints,
    this.onSelect,
    this.onStop,
    this.showHeader = true,
  });

  @override
  Widget build(BuildContext context) {
    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (showHeader) ...[
          Row(
            children: [
              const SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: AppColors.primary,
                ),
              ),
              const Gap(AppLayout.md),
              Expanded(
                child: Text(
                  context.l10n.searchingNearbyDevices,
                  style: context.semiB16.withColor(AppColors.white),
                ),
              ),
              if (onStop != null)
                TextButton(
                  onPressed: onStop,
                  child: Text(
                    context.l10n.stopWaiting,
                    style: context.semiB14.withColor(AppColors.primaryLighter),
                  ),
                ),
            ],
          ),
          const Gap(AppLayout.lg),
        ],
        Text(
          context.l10n.discoveredDevices,
          style: context.semiB14.withColor(AppColors.primaryLighter),
        ),
        const Gap(AppLayout.sm),
        Expanded(
          child: endpoints.isEmpty
              ? Center(
                  child: Text(
                    context.l10n.noDevicesFoundYet,
                    textAlign: TextAlign.center,
                    style: context.med14.withColor(AppColors.gray),
                  ),
                )
              : ListView.separated(
                  itemCount: endpoints.length,
                  separatorBuilder: (_, _) => const Gap(AppLayout.sm),
                  itemBuilder: (context, index) {
                    final endpoint = endpoints[index];
                    return ListTile(
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppLayout.radiusMd),
                        side: const BorderSide(color: AppColors.neutralBorder),
                      ),
                      tileColor: AppColors.surfaceLow,
                      leading: const Icon(
                        Icons.phone_android_rounded,
                        color: AppColors.primary,
                      ),
                      title: Text(
                        endpoint.endpointName,
                        style: context.semiB16.withColor(AppColors.white),
                      ),
                      trailing: const Icon(
                        Icons.link_rounded,
                        color: AppColors.primary,
                      ),
                      onTap: onSelect != null
                          ? () => onSelect!(endpoint)
                          : null,
                    );
                  },
                ),
        ),
      ],
    );

    if (showHeader) return content;

    return Container(
      padding: const EdgeInsets.all(AppLayout.lg),
      decoration: BoxDecoration(
        color: AppColors.surfaceLow,
        borderRadius: BorderRadius.circular(AppLayout.radiusLg),
        border: Border.all(color: AppColors.neutralBorder),
      ),
      child: content,
    );
  }
}
