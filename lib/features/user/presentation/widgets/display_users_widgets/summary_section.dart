import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:weider/core/extension/localization_on_string.dart';
import 'package:weider/core/extension/text_style_on_context.dart';
import 'package:weider/core/extension/with_color_on_text_style.dart';
import 'package:weider/core/routes.dart';
import 'package:weider/core/theme/app_colors.dart';
import 'package:weider/core/theme/app_layout.dart';
import 'package:weider/features/user/presentation/widgets/display_users_widgets/member_count_card.dart';

/// Privacy-safe member count summary shown on the Home screen.
class SummarySection extends StatelessWidget {
  const SummarySection({
    super.key,
    required this.totalMembers,
    required this.activeMembers,
    required this.expiredMembers,
  });

  final int totalMembers;
  final int activeMembers;
  final int expiredMembers;

  void _openMembers(BuildContext context, int option) =>
      Navigator.pushNamed(context, ScreensName.membersList, arguments: option);

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final textScale = MediaQuery.textScalerOf(context).scale(1.0);

    final activeCard = MemberCountCard(
      title: l10n.active,
      value: activeMembers,
      valueColor: AppColors.primary,
      onTap: () => _openMembers(context, 1),
    );
    final expiredCard = MemberCountCard(
      title: l10n.expiredLabel,
      value: expiredMembers,
      valueColor: AppColors.errorLight,
      info: Row(
        spacing: 5,
        children: [
          const Icon(
            Icons.warning_amber,
            color: AppColors.errorLight,
            size: 12,
          ),
          Flexible(
            child: Text(
              l10n.attentionRequiredSummary,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: context.reg12.withColor(AppColors.errorLight),
            ),
          ),
        ],
      ),
      onTap: () => _openMembers(context, 2),
    );

    return SliverLayoutBuilder(
      builder: (context, constraints) {
        final isExpanded = AppLayout.isWidthExpanded(
          constraints.crossAxisExtent,
        );
        final aspectRatio = textScale > 1.15 ? 1.05 : 1.3;
        final totalCard = MemberCountCard(
          title: l10n.totalMembers,
          value: totalMembers,
          valueColor: AppColors.white,
          horizontal: !isExpanded,
          onTap: () => _openMembers(context, 0),
        );

        if (isExpanded) {
          return SliverGrid(
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              crossAxisSpacing: AppLayout.md,
              mainAxisSpacing: AppLayout.md,
              childAspectRatio: aspectRatio,
            ),
            delegate: SliverChildListDelegate([
              totalCard,
              activeCard,
              expiredCard,
            ]),
          );
        }

        return SliverMainAxisGroup(
          slivers: [
            SliverToBoxAdapter(child: totalCard),
            const SliverGap(AppLayout.md),
            SliverGrid(
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: AppLayout.md,
                mainAxisSpacing: AppLayout.md,
                childAspectRatio: aspectRatio,
              ),
              delegate: SliverChildListDelegate([activeCard, expiredCard]),
            ),
          ],
        );
      },
    );
  }
}
