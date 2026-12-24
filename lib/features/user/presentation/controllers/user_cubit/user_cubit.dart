import 'dart:async';
import 'dart:developer';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fpdart/fpdart.dart';
import 'package:weider/core/constants/intervals/intervals.dart';
import 'package:weider/core/extension/extension_on_date_time.dart';
import 'package:weider/core/managers/image_manager.dart';
import 'package:weider/features/user/data/models/user_model/user_model.dart';
import 'package:weider/features/user/domain/repo_interface/user_repo_interface.dart';
import 'package:weider/features/user/domain/services/income_calculator.dart';
import 'package:weider/features/user/domain/services/payment_mode.dart';
import 'package:weider/features/user/domain/services/payment_totals.dart';
import 'package:weider/features/user/domain/services/payment_tracking_service.dart';
import 'package:weider/features/user/domain/usecases/store_user_use_case.dart';

import '../../../../../core/helpers/normalize_arabic.dart';

part 'user_state.dart';

typedef DeleteImageCallback = Future<void> Function(String imageName);
typedef CleanupOrphanedImagesCallback =
    Future<int> Function(Set<String> activeImageNames);

class UserCubit extends Cubit<UserState> {
  UserCubit({
    required UserRepoInterface repo,
    required StoreUserUseCase storeUserUseCase,
    DeleteImageCallback? deleteImage,
    CleanupOrphanedImagesCallback? cleanupOrphanedImages,
  }) : _storeUserUseCase = storeUserUseCase,
       _repo = repo,
       _deleteImage = deleteImage ?? ImageManager.delete,
       _cleanupOrphanedImages =
           cleanupOrphanedImages ?? ImageManager.cleanupOrphanedImages,
       super(UserState(users: {}));

  final UserRepoInterface _repo;
  final StoreUserUseCase _storeUserUseCase;
  final DeleteImageCallback _deleteImage;
  final CleanupOrphanedImagesCallback _cleanupOrphanedImages;
  bool _hasCleanedOrphans = false;

  Future<bool> putUser({
    required UserModel newUser,
    PaymentMode paymentMode = PaymentMode.full,
    double? initialAmountPaid,
    DateTime? paymentDueDate,
  }) async {
    if (state.isLoading(ActionType.putUser)) return false;
    final oldUser = state.users[newUser.id];
    final withPayment = oldUser == null
        ? PaymentModeHelper.applyInitialPayment(
            user: newUser,
            paymentMode: paymentMode,
            initialAmountPaid: initialAmountPaid,
            paymentDueDate: paymentDueDate,
          )
        : newUser;
    final updatedUser = oldUser == null
        ? withPayment
        : withPayment.updateVersion();
    emit(
      state
          .addUser(updatedUser)
          .updateAction(
            ActionType.putUser,
            status: RequestStatus.loading,
            clearError: true,
          ),
    );

    try {
      final result = await _storeUserUseCase.call(user: updatedUser);

      if (result.isLeft()) {
        final error = result.getLeft().toNullable()!;
        final rollbackState = oldUser == null
            ? state.removeUser(updatedUser.id)
            : state.addUser(oldUser);
        emit(
          rollbackState.updateAction(
            ActionType.putUser,
            status: RequestStatus.error,
            error: error.message ?? 'Failed To Save User',
          ),
        );
        return false;
      }

      emit(
        state.updateAction(ActionType.putUser, status: RequestStatus.success),
      );
      final oldImageName = oldUser?.imageName;
      if (oldImageName != null &&
          oldImageName.isNotEmpty &&
          oldImageName != updatedUser.imageName) {
        await _deleteImage(oldImageName);
      }
      unawaited(_storeUserUseCase.syncDailySummary(state.users.values));
      return true;
    } catch (e) {
      final rollbackState = oldUser == null
          ? state.removeUser(updatedUser.id)
          : state.addUser(oldUser);

      emit(
        rollbackState.updateAction(
          ActionType.putUser,
          status: RequestStatus.error,
          error: 'Failed To Save User',
        ),
      );
      return false;
    }
  }

  Future<void> removeUser({required String id}) async {
    if (state.isLoading(ActionType.deleteUser)) return;

    final oldUser = state.users[id];
    if (oldUser == null) return;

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
      final result = await _repo.removeUser(userId: id);

      if (result.isLeft()) {
        final error = result.getLeft().toNullable()!;
        emit(
          state
              .addUser(oldUser)
              .updateAction(
                ActionType.deleteUser,
                status: RequestStatus.error,
                error: error.message ?? 'Failed To Remove User',
              ),
        );
        return;
      }

      emit(
        state.updateAction(
          ActionType.deleteUser,
          status: RequestStatus.success,
        ),
      );
      final oldImageName = oldUser.imageName;
      if (oldImageName != null && oldImageName.isNotEmpty) {
        await _deleteImage(oldImageName);
      }
      unawaited(_cancelAndSyncAfterDelete(id));
    } catch (e) {
      emit(
        state
            .addUser(oldUser)
            .updateAction(
              ActionType.deleteUser,
              status: RequestStatus.error,
              error: 'Failed To Remove User',
            ),
      );
    }
  }

  ///* all users or filter users
  Future<void> getAllUsers() async {
    if (state.isLoading(ActionType.fetchUsers)) return;
    emit(
      state.updateAction(ActionType.fetchUsers, status: RequestStatus.loading),
    );
    final users = await _repo.getUsers();
    users.match(
      (l) => emit(
        state.updateAction(
          ActionType.fetchUsers,
          status: RequestStatus.error,
          error: "Failed To fetch Users",
        ),
      ),
      (r) {
        final usersMap = Map.fromEntries(
          r
              .sortWith((user) => user.endDate.expireDay, Order.orderInt)
              .map((user) => MapEntry(user.id, user)),
        );
        emit(
          state
              // .copyWith(users: usersMap, usersState: _seperateUsersState(users))
              .copyWith(users: usersMap)
              .updateAction(
                ActionType.fetchUsers,
                status: RequestStatus.success,
              ),
        );
        unawaited(_storeUserUseCase.syncDailySummary(usersMap.values));
        if (!_hasCleanedOrphans) {
          _hasCleanedOrphans = true;
          final activeImages = usersMap.values
              .map((u) => u.imageName)
              .whereType<String>()
              .where((name) => name.isNotEmpty)
              .toSet();
          unawaited(_cleanupOrphanedImages(activeImages));
        }
      },
    );
  }

  Future<void> filterUsers({required String userName}) async {
    if (state.isLoading(ActionType.filteredUsers)) return;
    emit(
      state.updateAction(
        ActionType.filteredUsers,
        status: RequestStatus.loading,
      ),
    );

    try {
      final users = state.filterUser(userName);

      emit(
        state
            .updateAction(
              ActionType.filteredUsers,
              status: RequestStatus.success,
            )
            .copyWith(filteredUser: users),
      );
    } catch (e) {
      emit(
        state.updateAction(
          ActionType.filteredUsers,
          status: RequestStatus.error,
          error: "Failed To filter Users",
        ),
      );
    }
  }

  Future<void> renew({
    required String userId,
    required Intervals interval,
    required DateTime renewDate,
    PaymentMode paymentMode = PaymentMode.full,
    double? initialAmountPaid,
    DateTime? paymentDueDate,
  }) async {
    if (state.isLoading(ActionType.putUser)) return;

    final oldUser = state.users[userId];
    if (oldUser == null) return;

    final updatedUser = PaymentModeHelper.buildRenewedUser(
      oldUser: oldUser,
      interval: interval,
      renewDate: renewDate,
      paymentMode: paymentMode,
      initialAmountPaid: initialAmountPaid,
      paymentDueDate: paymentDueDate,
    );
    await putUser(newUser: updatedUser);
  }

  Future<bool> recordPayment({
    required String userId,
    required int subscriptionIndex,
    required double amount,
    String? note,
  }) async {
    if (state.isLoading(ActionType.putUser)) return false;
    final oldUser = state.users[userId];
    if (oldUser == null) return false;

    final UserModel updatedUser;
    try {
      updatedUser = PaymentTrackingService.addPaymentToUser(
        user: oldUser,
        subscriptionIndex: subscriptionIndex,
        amount: amount,
        note: note,
      );
    } on Object {
      emit(
        state.updateAction(
          ActionType.putUser,
          status: RequestStatus.error,
          error: 'Failed To Record Payment',
        ),
      );
      return false;
    }

    emit(
      state
          .addUser(updatedUser)
          .updateAction(
            ActionType.putUser,
            status: RequestStatus.loading,
            clearError: true,
          ),
    );

    try {
      final result = await _storeUserUseCase.call(user: updatedUser);
      if (result.isLeft()) {
        final error = result.getLeft().toNullable()!;
        emit(
          state
              .addUser(oldUser)
              .updateAction(
                ActionType.putUser,
                status: RequestStatus.error,
                error: error.message ?? 'Failed To Record Payment',
              ),
        );
        return false;
      }

      emit(
        state.updateAction(ActionType.putUser, status: RequestStatus.success),
      );
      return true;
    } catch (_) {
      emit(
        state
            .addUser(oldUser)
            .updateAction(
              ActionType.putUser,
              status: RequestStatus.error,
              error: 'Failed To Record Payment',
            ),
      );
      return false;
    }
  }

  Future<void> _cancelAndSyncAfterDelete(String userId) async {
    await _storeUserUseCase.cancelForUser(userId);
    await _storeUserUseCase.syncDailySummary(state.users.values);
  }

  Future<void> rescheduleReminders() async {
    await _storeUserUseCase.rescheduleAll(state.users.values);
  }

  void selectUser(String? id) {
    if (state.selectedUserId == id) return;
    emit(state.copyWith(selectedUserId: id, clearSelectedUser: id == null));
  }

  void resetAction(ActionType action) {
    emit(state.resetAction(action));
  }
}
