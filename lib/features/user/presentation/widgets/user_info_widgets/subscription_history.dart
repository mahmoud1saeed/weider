import 'package:flutter/material.dart';
import 'package:weider/core/extension/localization_on_string.dart';
import 'package:weider/core/extension/text_style_on_context.dart';
import 'package:weider/core/extension/with_color_on_text_style.dart';
import 'package:weider/features/user/data/models/subscription_model/subscription_model.dart';
import 'package:weider/features/user/presentation/view/user_info_screen.dart';

import '../../../../../core/extension/extension_on_date_time.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../data/models/user_model/user_model.dart';

class SubscriptionHistory extends StatelessWidget {
  const SubscriptionHistory({super.key, required this.user});
  final UserModel user;
  @override
  Widget build(BuildContext context) {
    final subscriptions = user.subscriptions ?? const <SubscriptionModel>[];
    return CustomContainerData(
      title: context.l10n.subscriptionHistory,
      isSectionHeader: true,
      children: List.generate(
        subscriptions.length,
        (index) => SubscriptionCard(subscription: subscriptions[index]),
      ),
    );
  }
}

class SubscriptionCard extends StatelessWidget {
  const SubscriptionCard({super.key, required this.subscription});
  final SubscriptionModel subscription;
  @override
  Widget build(BuildContext context) {
    // final endDate = calcSubscriptonEndDate(subscription.startDate, subscription.intervalMonths);
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surfaceBright,
        borderRadius: BorderRadius.circular(12),
      ),
      padding: EdgeInsets.all(16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Icon(Icons.subscriptions_outlined, color: AppColors.primary),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                subscription.intervalMonths.intervalName,
                style: context.semiB16.withColor(AppColors.lightGray),
              ),
              Text(
                "${subscription.startDate.toFullYearMonthDay} ── ${subscription.endDate.toFullYearMonthDay}",
                style: context.med14.withColor(AppColors.lightGray),
              ),
            ],
          ),
          Text(
            subscription.price.toStringAsFixed(2),
            style: context.semiB16.withColor(AppColors.primary),
          ),
        ],
      ),
    );
  }
}
