import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:weider/features/user/presentation/controllers/user_cubit/user_cubit.dart';

import 'user_card_list.dart';

class DataListView extends StatelessWidget {
  const DataListView({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<UserCubit, UserState>(
      buildWhen: (previous, current) =>
          previous.users != current.users ||
          previous.filteredUser != current.filteredUser,
      builder: (context, state) {
        return UserCardList(
          users: state.filteredUser ?? state.users.values.toList(),
        );
      },
    );
  }
}
