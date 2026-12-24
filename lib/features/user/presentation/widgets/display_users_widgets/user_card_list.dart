import 'package:flutter/material.dart';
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

  @override
  Widget build(BuildContext context) {
    final textScale = MediaQuery.textScalerOf(context).scale(1.0);
    return SliverLayoutBuilder(
      builder: (context, constraints) {
        if (!highlightSelection &&
            AppLayout.isWidthExpanded(constraints.crossAxisExtent)) {
          final extent = textScale > 1.15 ? 276.0 : 244.0;
          return SliverGrid.builder(
            itemCount: users.length,
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: AppLayout.md,
              mainAxisSpacing: AppLayout.md,
              mainAxisExtent: extent,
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
