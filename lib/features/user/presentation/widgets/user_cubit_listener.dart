import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:weider/features/user/presentation/controllers/user_cubit/user_cubit.dart';

class UserCubitListener {
  const UserCubitListener._();

  static void listen(BuildContext context, UserState state) {
    if (state.isSuccess(ActionType.fetchUsers)) {
      context.read<UserCubit>().resetAction(ActionType.fetchUsers);
    }
    if (state.isSuccess(ActionType.putUser)) {
      context.read<UserCubit>().resetAction(ActionType.putUser);
    }
    if (state.isSuccess(ActionType.deleteUser)) {
      context.read<UserCubit>().resetAction(ActionType.deleteUser);
    }
    if (state.isSuccess(ActionType.filteredUsers)) {
      context.read<UserCubit>().resetAction(ActionType.filteredUsers);
    }
  }
}
