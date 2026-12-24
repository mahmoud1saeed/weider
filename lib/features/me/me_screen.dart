import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:weider/core/extension/localization_on_string.dart';
import 'package:weider/core/extension/text_style_on_context.dart';
import 'package:weider/core/responsive/adaptive_scaffold.dart';
import 'package:weider/core/responsive/responsive_center.dart';
import 'package:weider/core/routes.dart';
import 'package:weider/core/theme/app_colors.dart';
import 'package:weider/core/theme/app_layout.dart';
import 'package:weider/features/app_update/presentation/widgets/check_update_tile.dart';
import 'package:weider/features/cloud_backup/presentation/widgets/backup_settings_tile.dart';
import 'package:weider/features/me/my_animated_name.dart';

class MeScreen extends StatelessWidget {
  const MeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AdaptiveScaffold(
      currentRoute: ScreensName.meInfo,
      appBar: AppBar(title: Text(context.l10n.aboutApp)),
      body: SingleChildScrollView(
        child: ResponsiveCenter(
          maxWidth: AppLayout.contentMaxWidth,
          padding: const EdgeInsets.all(AppLayout.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                context.l10n.aboutAppDescription,
                style: context.semiB16.copyWith(
                  color: AppColors.primary,
                  wordSpacing: 5,
                ),
                softWrap: true,
              ),
              const SizedBox(height: 24),
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '${context.l10n.developerSignature} ',
                        style: context.semiB16.copyWith(
                          color: AppColors.primary,
                          wordSpacing: 5,
                        ),
                      ),
                      MyAnimatedName(),
                    ],
                  ),
                  Gap(20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '${context.l10n.phoneNumberLabel}: ',
                        style: context.semiB16.copyWith(
                          color: AppColors.primary,
                          wordSpacing: 5,
                        ),
                      ),
                      Text(
                        '01552483586',
                        style: context.semiB16.copyWith(
                          color: AppColors.primary,
                          wordSpacing: 5,
                        ),
                      ),
                    ],
                  ),
                  Gap(24),
                  const BackupSettingsTile(),
                  Gap(12),
                  const CheckUpdateTile(),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
