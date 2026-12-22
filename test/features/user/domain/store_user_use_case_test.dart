import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:weider/core/apis_helper/errors/app_error_model.dart';
import 'package:weider/core/constants/intervals/intervals.dart';
import 'package:weider/core/services/notification_generator.dart';
import 'package:weider/core/utils/timezone_helper.dart';
import 'package:weider/features/user/data/models/user_model/user_model.dart';
import 'package:weider/features/user/domain/repo_interface/user_repo_interface.dart';
import 'package:weider/features/user/domain/services/notifications/notification_request.dart';
import 'package:weider/features/user/domain/services/notifications/notification_service.dart';
import 'package:weider/features/user/domain/usecases/store_user_use_case.dart';
import 'package:weider/features/user/presentation/controllers/user_cubit/user_cubit.dart';
import 'package:weider/l10n/app_localizations.dart';

class _StubRepo implements UserRepoInterface {
  final Map<String, UserModel> store = {};

  @override
  Future<Either<AppErrorModel, List<UserModel>>> getUsers() async =>
      right(store.values.toList());

  @override
  Future<Either<AppErrorModel, Unit>> storeUser({
    required UserModel newUser,
  }) async {
    store[newUser.id] = newUser;
    return right(unit);
  }

  @override
  Future<Either<AppErrorModel, Unit>> removeUser({
    required String userId,
  }) async {
    store.remove(userId);
    return right(unit);
  }
}

class _RecordingNotificationService implements NotificationService {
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

void main() {
  setUpAll(() {
    configureLocalTimeZone();
  });

  late _StubRepo repo;
  late _RecordingNotificationService notifications;
  late ({int hour, int minute}) reminderTime;
  late bool dailySummaryEnabled;
  late tz.TZDateTime fakeNow;
  late Locale currentLocale;

  StoreUserUseCase buildUseCase() {
    return StoreUserUseCase(
      repo: repo,
      notificationService: notifications,
      getReminderTime: () async => reminderTime,
      getDailySummaryEnabled: () async => dailySummaryEnabled,
      getL10n: () => lookupAppLocalizations(currentLocale),
      nowProvider: () => fakeNow,
    );
  }

  UserModel makeUser({
    required String id,
    required String name,
    required DateTime startDate,
    Intervals interval = Intervals.month,
  }) {
    return UserModel(
      id: id,
      name: name,
      startDate: startDate,
      phone: '01552483586',
      intervalTime: interval,
      price: 300,
      version: 0,
    );
  }

  setUp(() {
    repo = _StubRepo();
    notifications = _RecordingNotificationService();
    reminderTime = (hour: 9, minute: 0);
    dailySummaryEnabled = true;
    currentLocale = const Locale('en');
    final today = DateTime.now();
    fakeNow = tz.TZDateTime(tz.local, today.year, today.month, today.day, 8, 0);
  });

  group('configureLocalTimeZone', () {
    test('sets tz.local offset matching reference DateTime offset', () {
      final now = DateTime.now();
      final location = configureLocalTimeZone(referenceNow: now);
      expect(tz.local, location);
      expect(
        tz.local.currentTimeZone.offset,
        now.timeZoneOffset.inMilliseconds,
      );
    });
  });

  group('StoreUserUseCase notification scheduling', () {
    test(
      'schedules 2 days before expiry + expiry day at custom reminder hour',
      () async {
        reminderTime = (hour: 18, minute: 30);
        final user = makeUser(
          id: 'u-1',
          name: 'Ali',
          startDate: DateTime.now(),
        );
        final useCase = buildUseCase();

        await useCase.call(user: user);

        expect(notifications.cancelledIds, [
          NotificationIdGenerator.reminderId('u-1'),
          NotificationIdGenerator.expiredId('u-1'),
        ]);
        expect(notifications.scheduled.length, 2);

        final reminderReq = notifications.scheduled[0];
        final expiredReq = notifications.scheduled[1];

        final expectedReminderDay = user.endDate.subtract(
          const Duration(days: 2),
        );
        expect(reminderReq.scheduleDate.year, expectedReminderDay.year);
        expect(reminderReq.scheduleDate.month, expectedReminderDay.month);
        expect(reminderReq.scheduleDate.day, expectedReminderDay.day);
        expect(reminderReq.scheduleDate.hour, 18);
        expect(reminderReq.scheduleDate.minute, 30);
        expect(reminderReq.body, contains('Ali'));

        expect(expiredReq.scheduleDate.year, user.endDate.year);
        expect(expiredReq.scheduleDate.month, user.endDate.month);
        expect(expiredReq.scheduleDate.day, user.endDate.day);
        expect(expiredReq.scheduleDate.hour, 18);
        expect(expiredReq.scheduleDate.minute, 30);
      },
    );

    test(
      'skips past pre-expiry reminder while keeping future expiry notification',
      () async {
        // Pick startDate so endDate is 1 day after today on any calendar day
        // (making the 2-day pre-expiry reminder in the past).
        final nowDate = DateTime.now();
        final today = DateTime(nowDate.year, nowDate.month, nowDate.day);
        var startDate = today.subtract(const Duration(days: 31));
        while (makeUser(
              id: 'probe',
              name: 'p',
              startDate: startDate,
            ).endDate.difference(today).inDays <
            1) {
          startDate = startDate.add(const Duration(days: 1));
        }

        final user = makeUser(id: 'u-soon', name: 'Sara', startDate: startDate);
        fakeNow = tz.TZDateTime(
          tz.local,
          nowDate.year,
          nowDate.month,
          nowDate.day,
          10,
          0,
        );
        reminderTime = (hour: 9, minute: 0);

        final useCase = buildUseCase();
        await useCase.call(user: user);

        expect(notifications.scheduled.length, 1);
        expect(
          notifications.scheduled.single.id,
          NotificationIdGenerator.expiredId('u-soon'),
        );
      },
    );

    test('uses Arabic localization when locale is ar', () async {
      currentLocale = const Locale('ar');
      final user = makeUser(
        id: 'u-ar',
        name: 'كريم',
        startDate: DateTime.now(),
      );
      final useCase = buildUseCase();

      await useCase.call(user: user);

      expect(notifications.scheduled.first.title, 'تذكير بالاشتراك');
      expect(notifications.scheduled.first.body, contains('كريم'));
    });

    test(
      'syncDailySummary schedules recurring summary only when needed',
      () async {
        final useCase = buildUseCase();
        final healthyUser = makeUser(
          id: 'u-ok',
          name: 'Healthy',
          startDate: DateTime.now(),
        );
        await useCase.syncDailySummary([healthyUser]);

        expect(
          notifications.cancelledIds,
          contains(NotificationIdGenerator.dailySummaryId),
        );
        expect(notifications.scheduled, isEmpty);

        final expiredUser = makeUser(
          id: 'u-exp',
          name: 'Expired',
          startDate: DateTime.now().subtract(const Duration(days: 60)),
        );
        reminderTime = (hour: 20, minute: 15);
        await useCase.syncDailySummary([healthyUser, expiredUser]);

        final summary = notifications.scheduled.single;
        expect(summary.id, NotificationIdGenerator.dailySummaryId);
        expect(summary.repeatDaily, isTrue);
        expect(summary.scheduleDate.hour, 20);
        expect(summary.scheduleDate.minute, 15);
        expect(summary.body, contains('1'));
      },
    );

    test(
      'UserCubit cancels notifications on delete and reschedules on renew',
      () async {
        final useCase = buildUseCase();
        final cubit = UserCubit(repo: repo, storeUserUseCase: useCase);
        addTearDown(cubit.close);

        final user = makeUser(
          id: 'u-cubit',
          name: 'Member',
          startDate: DateTime.now().subtract(const Duration(days: 60)),
        );
        await cubit.putUser(newUser: user);
        notifications.scheduled.clear();
        notifications.cancelledIds.clear();

        await cubit.renew(
          userId: 'u-cubit',
          interval: Intervals.month,
          renewDate: DateTime.now(),
        );

        expect(
          notifications.cancelledIds,
          containsAll([
            NotificationIdGenerator.reminderId('u-cubit'),
            NotificationIdGenerator.expiredId('u-cubit'),
          ]),
        );
        expect(
          notifications.scheduled
              .where((r) => r.id != NotificationIdGenerator.dailySummaryId)
              .length,
          2,
        );

        notifications.cancelledIds.clear();
        await cubit.removeUser(id: 'u-cubit');
        await Future<void>.delayed(Duration.zero);

        expect(
          notifications.cancelledIds,
          containsAll([
            NotificationIdGenerator.reminderId('u-cubit'),
            NotificationIdGenerator.expiredId('u-cubit'),
          ]),
        );
      },
    );
  });
}
