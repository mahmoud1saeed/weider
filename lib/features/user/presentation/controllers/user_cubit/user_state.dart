// ignore_for_file: public_member_api_docs, sort_constructors_first
part of 'user_cubit.dart';

enum RequestStatus { idle, loading, success, error }

enum ActionType { fetchUsers, putUser, deleteUser, filteredUsers }

class RequestState extends Equatable {
  final RequestStatus status;
  final String? error;

  const RequestState({this.status = RequestStatus.idle, this.error});

  RequestState copyWith({
    RequestStatus? status,
    String? error,
    bool clearError = false,
  }) {
    return RequestState(
      status: status ?? this.status,
      error: clearError ? null : error ?? this.error,
    );
  }

  // @override
  // String toString() {
  //   return """
  // status: ${status.name},
  // error: $error\n""";
  // }

  @override
  List<Object?> get props => [status, error];
}

class UserState extends Equatable {
  final Map<String, UserModel> users;
  final List<UserModel>? filteredUser;
  final Map<ActionType, RequestState> actions;
  final String? selectedUserId;

  ///* used only in loading state
  // final Set<String> deletingIds;
  // final Set<String> updatingIds;

  UserState({
    required this.users,
    this.actions = const {},
    this.filteredUser,
    this.selectedUserId,
    // required this.usersState,
  });

  int get usersCount => users.length;

  List<UserModel> filterUser(String text) {
    final query = normalizeArabic(text);

    return users.values
        .where(
          (user) =>
              normalizeArabic(user.name).contains(query.trim().toLowerCase()),
        )
        .toList();
  }

  late final List<UserModel> activeUsers = users.values
      .where((user) => user.isActive)
      .sortWith((user) => user.endDate.expireDay, Order.orderInt)
      .toList(growable: false);

  late final List<UserModel> inActiveUsers = users.values
      .where((user) => !user.isActive)
      .sortWith((user) => user.endDate.expireDay, Order.orderInt)
      .toList(growable: false);

  late final double totalMonthPrice = IncomeCalculator.monthlyIncome(
    users.values,
    DateTime.now(),
  );

  late final PaymentTotals paymentTotals = PaymentTotals.fromUsers(
    users.values,
  );

  bool get isFetchingUsers {
    return isLoading(ActionType.fetchUsers);
  }

  RequestState action(ActionType type) {
    return actions[type] ?? const RequestState();
  }

  UserState clearActions() {
    return copyWith(actions: {});
  }

  bool isLoading(ActionType type) {
    return action(type).status == RequestStatus.loading;
  }

  bool isSuccess(ActionType type) {
    return action(type).status == RequestStatus.success;
  }

  bool isError(ActionType type) {
    return action(type).status == RequestStatus.error;
  }

  String? actionError(ActionType type) {
    return action(type).error;
  }

  UserState addUser(UserModel user) {
    log("User Added : ${user.toString()}");
    return copyWith(users: {...users, user.id: user});
  }

  UserState removeUser(String userId) {
    final newUsers = Map<String, UserModel>.from(users)..remove(userId);

    return copyWith(
      users: newUsers,
      clearSelectedUser: selectedUserId == userId,
    );
  }

  UserState copyWith({
    Map<String, UserModel>? users,
    List<UserModel>? filteredUser,
    Map<ActionType, RequestState>? actions,
    String? selectedUserId,
    bool clearSelectedUser = false,
  }) {
    return UserState(
      users: users ?? this.users,
      actions: actions ?? this.actions,
      filteredUser: filteredUser ?? this.filteredUser,
      selectedUserId: clearSelectedUser
          ? null
          : selectedUserId ?? this.selectedUserId,
    );
  }

  UserState updateAction(
    ActionType type, {
    RequestStatus? status,
    String? error,
    bool clearError = false,
  }) {
    return copyWith(
      actions: {
        ...actions,
        type: (actions[type] ?? const RequestState()).copyWith(
          status: status,
          error: error,
          clearError: clearError,
        ),
      },
    );
  }

  UserState resetAction(ActionType type) {
    final newActions = {...actions};
    newActions.remove(type);

    return copyWith(actions: newActions);
  }

  @override
  List<Object?> get props => [users, filteredUser, actions, selectedUserId];

  @override
  bool get stringify => true;

  // UserStateModel _seperateUsersState(Iterable<UserModel> allUsers) {
  //   List<UserModel> active = [];
  //   List<UserModel> deactive = [];

  //   for (UserModel user in allUsers) {
  //     if (user.endDate.expireDay > 0) {
  //       active.add(user);
  //     } else {
  //       deactive.add(user);
  //     }
  //   }
  //   active.sort((a, b) {
  //     return a.endDate.compareTo(b.endDate);
  //   });
  //   return UserStateModel(active: active, deactive: deactive);
  // }
}
