import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:weider/core/utils/timezone_helper.dart';
import 'package:weider/core/apis_helper/errors/app_error_model.dart';
import 'package:weider/core/apis_helper/errors/enums/app_error_code.dart';
import 'package:weider/core/apis_helper/errors/enums/error_source.dart';
import 'package:weider/core/constants/intervals/intervals.dart';
import 'package:weider/features/user/data/models/subscription_model/subscription_model.dart';
import 'package:weider/features/user/data/models/user_model/user_model.dart';
import 'package:weider/features/user/domain/repo_interface/user_repo_interface.dart';
import 'package:weider/features/user/domain/services/notifications/notification_request.dart';
import 'package:weider/features/user/domain/services/notifications/notification_service.dart';
import 'package:weider/features/user/domain/services/payment_mode.dart';
import 'package:weider/features/user/domain/services/payment_tracking_service.dart';
import 'package:weider/features/user/domain/usecases/store_user_use_case.dart';
import 'package:weider/features/user/presentation/controllers/user_cubit/user_cubit.dart';

class FakeUserRepo implements UserRepoInterface {
  final Map<String, UserModel> store = {};
  bool failGetUsers = false;
  bool failStore = false;
  bool failRemove = false;
  bool throwOnStore = false;
  bool throwOnRemove = false;

  @override
  Future<Either<AppErrorModel, List<UserModel>>> getUsers() async {
    if (failGetUsers) {
      return left(
        AppErrorModel(
          code: AppErrorCode.storage,
          source: ErrorSource.storage,
          message: 'read failed',
        ),
      );
    }
    return right(store.values.toList());
  }

  @override
  Future<Either<AppErrorModel, Unit>> storeUser({
    required UserModel newUser,
  }) async {
    if (failStore) {
      return left(
        AppErrorModel(
          code: AppErrorCode.storage,
          source: ErrorSource.storage,
          message: 'store failed',
        ),
      );
    }
    if (throwOnStore) {
      throw Exception('disk full');
    }
    store[newUser.id] = newUser;
    return right(unit);
  }

  @override
  Future<Either<AppErrorModel, Unit>> removeUser({
    required String userId,
  }) async {
    if (failRemove) {
      return left(
        AppErrorModel(
          code: AppErrorCode.storage,
          source: ErrorSource.storage,
          message: 'remove failed',
        ),
      );
    }
    if (throwOnRemove) {
      throw Exception('delete failed');
    }
    store.remove(userId);
    return right(unit);
  }
}

class FakeNotificationService implements NotificationService {
  final List<NotificationRequest> shownNow = [];
  final List<NotificationRequest> scheduled = [];
  final List<int> cancelledIds = [];

  @override
  Future<void> init() async {}

  @override
  Future<void> requestPermission() async {}

  @override
  Future<void> showNow({required NotificationRequest request}) async {
    shownNow.add(request);
  }

  @override
  Future<void> schedule({required NotificationRequest request}) async {
    scheduled.add(request);
  }

  @override
  Future<void> cancel({required int notificationId}) async {
    cancelledIds.add(notificationId);
  }

  @override
  Future<void> cancelAll() async {}
}

UserModel _user({
  required String id,
  required String name,
  DateTime? startDate,
  Intervals interval = Intervals.month,
  double price = 300,
  int version = 0,
}) {
  return UserModel(
    id: id,
    name: name,
    startDate: startDate ?? DateTime.now(),
    phone: '01552483586',
    intervalTime: interval,
    price: price,
    version: version,
  );
}

void main() {
  setUpAll(() {
    configureLocalTimeZone();
  });

  late FakeUserRepo repo;
  late FakeNotificationService notifications;
  late UserCubit cubit;

  setUp(() {
    repo = FakeUserRepo();
    notifications = FakeNotificationService();
    cubit = UserCubit(
      repo: repo,
      storeUserUseCase: StoreUserUseCase(
        repo: repo,
        notificationService: notifications,
        getReminderTime: () async => (hour: 9, minute: 0),
        getDailySummaryEnabled: () async => false,
      ),
    );
  });

  tearDown(() async {
    await cubit.close();
  });

  group('UserCubit.getAllUsers', () {
    test('loads users sorted by remaining days and emits success', () async {
      final later = _user(
        id: '2',
        name: 'Later',
        startDate: DateTime.now().add(const Duration(days: 10)),
      );
      final sooner = _user(
        id: '1',
        name: 'Sooner',
        startDate: DateTime.now().subtract(const Duration(days: 10)),
      );
      repo.store['2'] = later;
      repo.store['1'] = sooner;

      await cubit.getAllUsers();

      expect(cubit.state.isSuccess(ActionType.fetchUsers), isTrue);
      expect(cubit.state.users.keys.toList(), ['1', '2']);
    });

    test('emits error when repository returns Left', () async {
      repo.failGetUsers = true;

      await cubit.getAllUsers();

      expect(cubit.state.isError(ActionType.fetchUsers), isTrue);
      expect(cubit.state.actionError(ActionType.fetchUsers), isNotNull);
    });
  });

  group('UserCubit.putUser', () {
    test('adds a new user and schedules notifications', () async {
      final newUser = _user(id: 'u1', name: 'Ahmed');

      await cubit.putUser(newUser: newUser);

      expect(cubit.state.isSuccess(ActionType.putUser), isTrue);
      expect(cubit.state.users['u1'], newUser);
      expect(repo.store['u1'], newUser);
      expect(notifications.cancelledIds.length, 2);
      expect(notifications.scheduled.length, 2);
    });

    test('updates existing user and increments version', () async {
      final initial = _user(id: 'u1', name: 'Ahmed', version: 0);
      await cubit.putUser(newUser: initial);

      final edited = initial.copyWith(name: 'Ahmed Updated');
      await cubit.putUser(newUser: edited);

      expect(cubit.state.isSuccess(ActionType.putUser), isTrue);
      expect(cubit.state.users['u1']!.name, 'Ahmed Updated');
      expect(cubit.state.users['u1']!.version, 1);
    });

    test('rolls back added user when StoreUserUseCase throws', () async {
      final newUser = _user(id: 'u-fail', name: 'Rollback');
      repo.throwOnStore = true;

      await cubit.putUser(newUser: newUser);

      expect(cubit.state.isError(ActionType.putUser), isTrue);
      expect(cubit.state.users.containsKey('u-fail'), isFalse);
    });

    test(
      'rolls back added user and returns false when repo returns Left',
      () async {
        final newUser = _user(id: 'u-left', name: 'Left Failure');
        repo.failStore = true;

        final ok = await cubit.putUser(newUser: newUser);

        expect(ok, isFalse);
        expect(cubit.state.isError(ActionType.putUser), isTrue);
        expect(cubit.state.actionError(ActionType.putUser), 'store failed');
        expect(cubit.state.users.containsKey('u-left'), isFalse);
        expect(notifications.scheduled, isEmpty);
      },
    );

    test('rolls back edited user to previous version on failure', () async {
      final initial = _user(id: 'u1', name: 'Original', version: 0);
      await cubit.putUser(newUser: initial);

      repo.throwOnStore = true;
      await cubit.putUser(newUser: initial.copyWith(name: 'Broken'));

      expect(cubit.state.isError(ActionType.putUser), isTrue);
      expect(cubit.state.users['u1']!.name, 'Original');
      expect(cubit.state.users['u1']!.version, 0);
    });
  });

  group('UserCubit.removeUser', () {
    test('removes user from state and repository', () async {
      final user = _user(id: 'u1', name: 'Remove Me');
      await cubit.putUser(newUser: user);

      await cubit.removeUser(id: 'u1');

      expect(cubit.state.isSuccess(ActionType.deleteUser), isTrue);
      expect(cubit.state.users.containsKey('u1'), isFalse);
      expect(repo.store.containsKey('u1'), isFalse);
    });

    test('rolls back removed user when repository throws', () async {
      final user = _user(id: 'u1', name: 'Keep Me');
      await cubit.putUser(newUser: user);

      repo.throwOnRemove = true;
      await cubit.removeUser(id: 'u1');

      expect(cubit.state.isError(ActionType.deleteUser), isTrue);
      expect(cubit.state.users['u1'], user);
    });

    test('rolls back removed user when repository returns Left', () async {
      final user = _user(id: 'u1', name: 'Keep Me Left');
      await cubit.putUser(newUser: user);

      repo.failRemove = true;
      await cubit.removeUser(id: 'u1');

      expect(cubit.state.isError(ActionType.deleteUser), isTrue);
      expect(cubit.state.actionError(ActionType.deleteUser), 'remove failed');
      expect(cubit.state.users['u1'], user);
    });
  });

  group('UserCubit.renew', () {
    test(
      'extends active user from endDate + 1 day and archives plan',
      () async {
        final active = _user(
          id: 'u-active',
          name: 'Active',
          startDate: DateTime.now(),
          interval: Intervals.month,
          price: 300,
        );
        await cubit.putUser(newUser: active);

        final customRenewDate = DateTime(2026, 1, 1);
        await cubit.renew(
          userId: 'u-active',
          interval: Intervals.threeMonth,
          renewDate: customRenewDate,
        );

        final renewed = cubit.state.users['u-active']!;
        expect(renewed.intervalTime, Intervals.threeMonth);
        expect(renewed.startDate, active.endDate.add(const Duration(days: 1)));
        expect(renewed.subscriptions?.length, 1);
        expect(renewed.subscriptions!.first.startDate, active.startDate);
        expect(renewed.subscriptions!.first.intervalMonths, Intervals.month);
      },
    );

    test(
      'renews expired user starting from renewDate and archives plan',
      () async {
        final expired = _user(
          id: 'u-expired',
          name: 'Expired',
          startDate: DateTime.now().subtract(const Duration(days: 90)),
          interval: Intervals.month,
          price: 250,
        );
        await cubit.putUser(newUser: expired);

        final renewDate = DateTime.now();
        await cubit.renew(
          userId: 'u-expired',
          interval: Intervals.sixMonth,
          renewDate: renewDate,
        );

        final renewed = cubit.state.users['u-expired']!;
        expect(renewed.intervalTime, Intervals.sixMonth);
        expect(renewed.startDate, renewDate);
        expect(renewed.subscriptions?.length, 1);
        expect(renewed.subscriptions!.first.price, 250);
      },
    );

    test('ignores renew when userId does not exist', () async {
      await cubit.renew(
        userId: 'missing-id',
        interval: Intervals.month,
        renewDate: DateTime(2026, 5, 1),
      );

      expect(cubit.state.users, isEmpty);
    });
  });

  group('UserCubit.filterUsers', () {
    test('filters users with Arabic normalization', () async {
      await cubit.putUser(
        newUser: _user(id: '1', name: 'أحمد سعيد'),
      );
      await cubit.putUser(
        newUser: _user(id: '2', name: 'مصطفى علي'),
      );

      await cubit.filterUsers(userName: 'احمد');

      expect(cubit.state.isSuccess(ActionType.filteredUsers), isTrue);
      expect(cubit.state.filteredUser?.map((u) => u.id).toList(), ['1']);

      await cubit.filterUsers(userName: 'علي');
      expect(cubit.state.filteredUser?.map((u) => u.id).toList(), ['2']);
    });

    test('memoizes activeUsers and inActiveUsers per UserState instance', () {
      final state = UserState(
        users: {
          '1': _user(id: '1', name: 'Active', startDate: DateTime.now()),
          '2': _user(
            id: '2',
            name: 'Expired',
            startDate: DateTime.now().subtract(const Duration(days: 90)),
          ),
        },
      );

      expect(identical(state.activeUsers, state.activeUsers), isTrue);
      expect(identical(state.inActiveUsers, state.inActiveUsers), isTrue);
      expect(state.activeUsers.map((u) => u.id).toList(), ['1']);
      expect(state.inActiveUsers.map((u) => u.id).toList(), ['2']);
    });
  });

  group('UserCubit payment tracking', () {
    test('putUser with partial and deferred modes omits due date', () async {
      final partialUser = _user(id: 'p1', name: 'Partial Member', price: 400);
      final savedPartial = await cubit.putUser(
        newUser: partialUser,
        paymentMode: PaymentMode.partial,
        initialAmountPaid: 150,
      );
      expect(savedPartial, isTrue);
      final pSub = cubit.state.users['p1']!.subscriptions!.single;
      expect(pSub.paymentStatus, PaymentStatus.partial);
      expect(pSub.amountPaid, 150);
      expect(pSub.remainingAmount, 250);
      expect(pSub.paymentDueDate, isNull);

      final deferredUser = _user(id: 'p2', name: 'Deferred Member', price: 300);
      final savedDeferred = await cubit.putUser(
        newUser: deferredUser,
        paymentMode: PaymentMode.deferred,
      );
      expect(savedDeferred, isTrue);
      final dSub = cubit.state.users['p2']!.subscriptions!.single;
      expect(dSub.paymentStatus, PaymentStatus.unpaid);
      expect(dSub.amountPaid, 0);
      expect(dSub.remainingAmount, 300);
      expect(dSub.paymentDueDate, isNull);
    });

    test(
      'renew with partial payment without due date preserves history',
      () async {
        final member = _user(
          id: 'r1',
          name: 'Renew Partial',
          startDate: DateTime.now(),
          price: 300,
        );
        await cubit.putUser(newUser: member);

        await cubit.renew(
          userId: 'r1',
          interval: Intervals.month,
          renewDate: DateTime.now(),
          paymentMode: PaymentMode.partial,
          initialAmountPaid: 120,
        );

        final renewed = cubit.state.users['r1']!;
        expect(renewed.subscriptions, hasLength(2));
        expect(renewed.subscriptions!.first.paymentStatus, PaymentStatus.paid);
        final activeSub = renewed.subscriptions!.last;
        expect(activeSub.paymentStatus, PaymentStatus.partial);
        expect(activeSub.amountPaid, 120);
        expect(activeSub.remainingAmount, 180);
        expect(activeSub.paymentDueDate, isNull);
      },
    );

    test(
      'renew with deferred payment without due date does not duplicate prior tracked plan',
      () async {
        final member = _user(
          id: 'r2',
          name: 'Renew Deferred',
          startDate: DateTime.now(),
          price: 500,
        );
        await cubit.putUser(
          newUser: member,
          paymentMode: PaymentMode.partial,
          initialAmountPaid: 200,
        );

        await cubit.renew(
          userId: 'r2',
          interval: Intervals.threeMonth,
          renewDate: DateTime.now(),
          paymentMode: PaymentMode.deferred,
        );

        final renewed = cubit.state.users['r2']!;
        expect(renewed.subscriptions, hasLength(2));
        expect(renewed.subscriptions!.first.remainingAmount, 300);
        final nextSub = renewed.subscriptions!.last;
        expect(nextSub.paymentStatus, PaymentStatus.unpaid);
        expect(nextSub.amountPaid, 0);
        expect(nextSub.remainingAmount, 500);
        expect(nextSub.paymentDueDate, isNull);
      },
    );

    test(
      'recordPayment appends installment, clears due date, and stamps UTC updatedAt',
      () async {
        final start = DateTime.utc(2026, 2, 1);
        final initialSub = PaymentTrackingService.markPartialPayment(
          startDate: start,
          intervalMonths: Intervals.month,
          price: 400,
          paidAmount: 150,
          paymentDueDate: DateTime.utc(2026, 2, 15),
          paymentId: 'init-1',
        );
        final user = UserModel(
          id: 'pay-1',
          name: 'Installment Member',
          startDate: start,
          phone: '01000000000',
          intervalTime: Intervals.month,
          price: 400,
          subscriptions: [initialSub],
          updatedAt: DateTime.utc(2026, 2, 1),
          version: 1,
        );
        repo.store[user.id] = user;
        await cubit.getAllUsers();

        final ok = await cubit.recordPayment(
          userId: 'pay-1',
          subscriptionIndex: 0,
          amount: 250,
          note: 'Final settlement',
        );

        expect(ok, isTrue);
        final updated = cubit.state.users['pay-1']!;
        expect(updated.version, 2);
        expect(updated.updatedAt, isNotNull);
        expect(updated.updatedAt!.isUtc, isTrue);
        final sub = updated.subscriptions!.single;
        expect(sub.paymentStatus, PaymentStatus.paid);
        expect(sub.amountPaid, 400);
        expect(sub.remainingAmount, 0);
        expect(sub.paymentDueDate, isNull);
        expect(sub.payments, hasLength(2));
        expect(sub.payments!.last.note, 'Final settlement');
        expect(cubit.state.paymentTotals.totalPending, 0);
      },
    );

    test('recordPayment rolls back when repository store fails', () async {
      final user = _user(id: 'pay-fail', name: 'Rollback Pay', price: 300);
      await cubit.putUser(
        newUser: user,
        paymentMode: PaymentMode.partial,
        initialAmountPaid: 100,
      );
      repo.failStore = true;

      final ok = await cubit.recordPayment(
        userId: 'pay-fail',
        subscriptionIndex: 0,
        amount: 200,
      );

      expect(ok, isFalse);
      expect(cubit.state.isError(ActionType.putUser), isTrue);
      final persisted = cubit.state.users['pay-fail']!;
      expect(persisted.subscriptions!.single.amountPaid, 100);
      expect(persisted.subscriptions!.single.remainingAmount, 200);
    });
  });
}
