import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:weider/features/user/presentation/controllers/user_cubit/user_cubit.dart';

import 'user_card_list.dart';

class DataListView extends StatefulWidget {
  const DataListView({super.key});
  @override
  State<DataListView> createState() => _DataListViewState();
}

class _DataListViewState extends State<DataListView> {
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<UserCubit, UserState>(
      builder: (context, state) {
        return UserCardList(
          users:
              state.isLoading(ActionType.filteredUsers) ||
                  state.isSuccess(ActionType.filteredUsers)
              ? state.filteredUser ?? state.users.values.toList()
              : state.users.values.toList(),
        );
      },
    );
  }
}
