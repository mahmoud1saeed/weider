import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';
import 'package:weider/core/extension/localization_on_string.dart';
import 'package:weider/core/extension/text_style_on_context.dart';
import 'package:weider/core/extension/with_color_on_text_style.dart';
import 'package:weider/core/responsive/adaptive_scaffold.dart';
import 'package:weider/core/responsive/responsive_center.dart';
import 'package:weider/core/routes.dart';
import 'package:weider/core/theme/app_colors.dart';
import 'package:weider/core/theme/app_layout.dart';
import 'package:weider/features/user/presentation/controllers/user_cubit/user_cubit.dart';
import 'package:weider/features/user/presentation/widgets/finance/finance_summary_grid.dart';
import 'package:weider/features/user/presentation/widgets/finance/pending_members_section.dart';

/// Dedicated private screen for gym revenue, collected totals, and receivables.
class FinanceScreen extends StatefulWidget {
  const FinanceScreen({super.key});

  @override
  State<FinanceScreen> createState() => _FinanceScreenState();
}

class _FinanceScreenState extends State<FinanceScreen> {
  bool _amountsHidden = false;

  void _toggleVisibility() => setState(() => _amountsHidden = !_amountsHidden);

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AdaptiveScaffold(
      currentRoute: ScreensName.finance,
      appBar: AppBar(
        title: Text(
          l10n.finance,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: context.semiB18.withColor(AppColors.white),
        ),
        actions: [
          Padding(
            padding: const EdgeInsetsDirectional.only(end: AppLayout.sm),
            child: IconButton(
              tooltip: _amountsHidden ? l10n.showAmounts : l10n.hideAmounts,
              onPressed: _toggleVisibility,
              icon: Icon(
                _amountsHidden
                    ? Icons.visibility_off_outlined
                    : Icons.visibility_outlined,
                color: AppColors.white,
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () => context.read<UserCubit>().getAllUsers(),
          child: BlocBuilder<UserCubit, UserState>(
            buildWhen: (previous, current) => previous.users != current.users,
            builder: (context, state) {
              return ResponsiveCenter(
                maxWidth: 1000,
                child: CustomScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  slivers: [
                    SliverPadding(
                      padding: const EdgeInsetsDirectional.all(AppLayout.lg),
                      sliver: SliverMainAxisGroup(
                        slivers: [
                          FinanceSummaryGrid(
                            monthRevenue: state.totalMonthPrice,
                            paymentTotals: state.paymentTotals,
                            amountsHidden: _amountsHidden,
                          ),
                          const SliverGap(AppLayout.xl),
                          PendingMembersSection(
                            users: state.users.values,
                            amountsHidden: _amountsHidden,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
