import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:weider/core/extension/device_info_on_num.dart';
import 'package:weider/core/theme/app_layout.dart';

import '../../../data/models/user_model/user_model.dart';
import 'dismissible_user_card.dart';

class UserCardList extends StatelessWidget {
  const UserCardList({
    super.key,
    required this.users,
    this.highlightSelection = false,
    this.onUserSelected,
  });

  final List<UserModel> users;
  final bool highlightSelection;
  final ValueChanged<String>? onUserSelected;

  static double _gridMainAxisExtent(BuildContext context) {
    final textScale = MediaQuery.textScalerOf(context).scale(1.0).clamp(1.0, 2.0);
    // ImageReview uses 24.sp(context); guard against small screens + large text.
    final headerHeight = math.max(24.sp(context), 40.0 * textScale);
    // Card padding (24) + up to 3 Column gaps (36) + badge chrome (12) + contact chrome (28).
    const verticalChrome = 24.0 + 36.0 + 12.0 + 28.0;
    final textContentHeight =
        (30.0 + 20.0) * textScale + math.max(50.0, 50.0 * textScale);
    return verticalChrome + headerHeight + textContentHeight;
  }

  @override
  Widget build(BuildContext context) {
    return SliverLayoutBuilder(
      builder: (context, constraints) {
        if (!highlightSelection &&
            AppLayout.isWidthExpanded(constraints.crossAxisExtent)) {
          return SliverGrid.builder(
            itemCount: users.length,
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: AppLayout.md,
              mainAxisSpacing: AppLayout.md,
              mainAxisExtent: _gridMainAxisExtent(context),
            ),
            itemBuilder: (context, index) => DismissibleUserCard(
              users: users,
              index: index,
              margin: EdgeInsets.zero,
            ),
          );
        }

        return SliverList.builder(
          itemCount: users.length,
          itemBuilder: (context, index) {
            final userId = users[index].id;
            return DismissibleUserCard(
              users: users,
              index: index,
              highlightSelection: highlightSelection,
              onTap: onUserSelected == null
                  ? null
                  : () => onUserSelected!(userId),
            );
          },
        );
      },
    );
  }
}
