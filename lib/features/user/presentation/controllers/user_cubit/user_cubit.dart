import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fpdart/fpdart.dart';
import 'package:weider/core/constants/intervals/intervals.dart';
import 'package:weider/core/extension/extension_on_date_time.dart';
import 'package:weider/features/user/data/models/subscription_model/subscription_model.dart';
import 'package:weider/features/user/data/models/user_model/user_model.dart';
import 'package:weider/features/user/domain/repo_interface/user_repo_interface.dart';
import 'package:weider/features/user/domain/services/income_calculator.dart';
import 'package:weider/features/user/domain/services/notification_service.dart';

part 'user_state.dart';

class UserCubit extends Cubit<UserState> {
  UserCubit({
    required UserRepoInterface repo,
    required NotificationService notificationService,
  }) : _notificationService = notificationService,
       _repo = repo,
       super(UserState(users: {}));

  final UserRepoInterface _repo;
  final NotificationService _notificationService;

  UserModel? removedUser;

  Future<void> putUser({required UserModel newUser}) async {
    if (state.isLoading(ActionType.putUser)) return;
    removedUser = newUser;
    emit(
      state
          .addUser(newUser)
          .updateAction(
            ActionType.putUser,
            status: RequestStatus.loading,
            clearError: true,
          ),
    );

    try {
      await _repo.storeUser(newUser: newUser);

      /// remove notification depending on user
      /// add notification again
      _notificationService.cancelUserNotifications(newUser.id);
      _notificationService.scheduleUserNotifications(newUser);
      emit(
        state.updateAction(ActionType.putUser, status: RequestStatus.success),

        ///* add user to state
      );

      removedUser = null;
    } catch (e) {
      emit(
        state
            .updateAction(
              ActionType.putUser,
              status: RequestStatus.error,
              error: "Failed To Create New User",
            )
            .removeUser(removedUser!.id),
      );
    }
  }

  Future<void> removeUser({required String id}) async {
    if (state.isLoading(ActionType.deleteUser)) return;
    removedUser = state.users[id];
    emit(
      state
          .removeUser(id)
          .updateAction(
            ActionType.deleteUser,
            status: RequestStatus.loading,
            clearError: true,
          ),
    );
    try {
      await _repo.removeUser(userId: id);

      emit(
        state.updateAction(ActionType.deleteUser, status: RequestStatus.success),
      );

      removedUser = null;
    } catch (e) {
      emit(
        state
            .updateAction(
              ActionType.deleteUser,
              status: RequestStatus.error,
              error: "Failed To Remove User",
            )
            .addUser(removedUser!),
      );
    }
  }

  ///* all users or filter users
  Future<void> getAllUsers() async {
    if (state.isLoading(ActionType.fetchUsers)) return;
    emit(
      state.updateAction(ActionType.fetchUsers, status: RequestStatus.loading),
    );
    try {
      final users = await _repo.getUsers();

      final usersMap = Map.fromEntries(
        users
            .sortWith((user) => user.endDate.expireDay, Order.orderInt)
            .map((user) => MapEntry(user.id, user)),
      );
      emit(
        state
            // .copyWith(users: usersMap, usersState: _seperateUsersState(users))
            .copyWith(users: usersMap)
            .updateAction(ActionType.fetchUsers, status: RequestStatus.success),
      );
    } catch (e) {
      emit(
        state.updateAction(
          ActionType.fetchUsers,
          status: RequestStatus.error,
          error: "Failed To fetch Users",
        ),
      );
    }
  }

  // Future<void> getFilteredUsers({String? searchByName}) async {
  //   if (state.isLoading(ActionType.filteredUsers)) return;
  //   emit(
  //     state.updateAction(
  //       ActionType.filteredUsers,
  //       status: RequestStatus.loading,
  //     ),
  //   );
  //   try {
  //     final users = await _repo.filterUsers(userName: searchByName);
  //     emit(
  //       state
  //           .copyWith(
  //             filteredUsers: Map.fromEntries(
  //               users.map((user) => MapEntry(user.id, user)),
  //             ),
  //             // usersState: _seperateUsersState(users),
  //           )
  //           .updateAction(
  //             ActionType.filteredUsers,
  //             status: RequestStatus.success,
  //           ),
  //     );
  //   } catch (e) {
  //     emit(
  //       state.updateAction(
  //         ActionType.filteredUsers,
  //         status: RequestStatus.error,
  //         error: "Failed To fetch Users",
  //       ),
  //     );
  //   }
  // }

  Future<void> renew({
    required String userId,
    required Intervals interval,
    required DateTime renewDate,
  }) async {
    if (state.isLoading(ActionType.putUser)) return;

    final oldUser = state.users[userId]!;

    final newStartDate = oldUser.isActive
        ? oldUser.endDate.add(const Duration(days: 1))
        : renewDate;

    try {
      final updatedUser = oldUser
          .addSubscription(
            SubscriptionModel(
              startDate: oldUser.startDate,
              plan: oldUser.intervalTime!,
              price: oldUser.price,
            ),
          )
          .copyWith(startDate: newStartDate, intervalTime: interval);
      await putUser(newUser: updatedUser);
    } catch (e) {
      emit(state.updateAction(ActionType.putUser, error: e.toString()));
    }
  }
}
