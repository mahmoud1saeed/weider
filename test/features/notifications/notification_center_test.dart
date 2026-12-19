import 'dart:io';
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:weider/core/apis_helper/errors/app_error_model.dart';
import 'package:weider/core/constants/adapter_keys.dart';
import 'package:weider/core/constants/intervals/intervals.dart';
import 'package:weider/core/services/notification_generator.dart';
import 'package:weider/core/utils/timezone_helper.dart';
import 'package:weider/features/notifications/data/data_sources/notification_log_local_data_source.dart';
import 'package:weider/features/notifications/data/models/notification_log_model.dart';
import 'package:weider/features/notifications/presentation/controllers/notification_center_cubit.dart';
import 'package:weider/features/notifications/presentation/controllers/notification_center_state.dart';
import 'package:weider/features/user/data/models/user_model/user_model.dart';
import 'package:weider/features/user/domain/repo_interface/user_repo_interface.dart';
import 'package:weider/features/user/domain/services/notifications/notification_request.dart';
import 'package:weider/features/user/domain/services/notifications/notification_service.dart';
import 'package:weider/features/user/domain/usecases/store_user_use_case.dart';
import 'package:weider/l10n/app_localizations.dart';

class _FakeUserRepo implements UserRepoInterface {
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

class _NoopNotificationService implements NotificationService {
  @override
  Future<void> init() async {}

  @override
  Future<void> requestPermission() async {}

  @override
  Future<void> showNow({required NotificationRequest request}) async {}

  @override
  Future<void> schedule({required NotificationRequest request}) async {}

  @override
  Future<void> cancel({required int notificationId}) async {}

  @override
  Future<void> cancelAll() async {}
}

void main() {
  late Directory tempDir;
  late Box<NotificationLogModel> box;
  late NotificationLogLocalDataSource dataSource;
  final baseNow = DateTime.utc(2026, 12, 19, 12, 0);

  setUpAll(() async {
    configureLocalTimeZone();
    tempDir = await Directory.systemTemp.createTemp('weider_notif_test_');
    Hive.init(tempDir.path);
    if (!Hive.isAdapterRegistered(AdapterKeys.notificationLog)) {
      Hive.registerAdapter<NotificationLogModel>(NotificationLogModelAdapter());
    }
  });

  tearDownAll(() async {
    await Hive.close();
    if (await tempDir.exists()) {
      await tempDir.delete(recursive: true);
    }
  });

  setUp(() async {
    box = await Hive.openBox<NotificationLogModel>('test_notifications_box');
    dataSource = NotificationLogLocalDataSource(box: box);
  });

  tearDown(() async {
    await box.clear();
    await box.close();
    await Hive.deleteBoxFromDisk('test_notifications_box');
  });

  NotificationLogModel makeLog({
    required String type,
    required DateTime scheduledAt,
    String? userId,
    int notificationId = 1,
    String title = 'Title',
    String body = 'Body',
    bool isRead = false,
    bool isDismissed = false,
  }) {
    final utc = scheduledAt.toUtc();
    return NotificationLogModel(
      id: NotificationLogModel.buildId(
        type: type,
        scheduledAt: utc,
        userId: userId,
      ),
      notificationId: notificationId,
      title: title,
      body: body,
      scheduledAt: utc,
      userId: userId,
      type: type,
      isRead: isRead,
      isDismissed: isDismissed,
    );
  }

  group('NotificationLogModel Hive adapter', () {
    test('round-trips all fields preserving UTC timestamp', () async {
      final localTime = DateTime(2026, 12, 19, 9, 30);
      final model = makeLog(
        type: NotificationLogModel.typePreExpiry,
        scheduledAt: localTime,
        userId: 'u-1',
        notificationId: 42,
        title: 'Reminder',
        body: 'Ali expires soon',
        isRead: true,
      );

      await box.put(model.id, model);
      await box.close();
      box = await Hive.openBox<NotificationLogModel>('test_notifications_box');

      final restored = box.get(model.id);
      expect(restored, isNotNull);
      expect(restored, equals(model));
      expect(restored!.scheduledAt.isUtc, isTrue);
      expect(restored.userId, 'u-1');
      expect(restored.isRead, isTrue);
      expect(restored.isDismissed, isFalse);
    });
  });

  group('NotificationLogLocalDataSource', () {
    test(
      'getDeliveredLogs hides future & dismissed logs, sorts newest first',
      () async {
        final older = makeLog(
          type: NotificationLogModel.typePreExpiry,
          userId: 'u-1',
          scheduledAt: baseNow.subtract(const Duration(hours: 5)),
        );
        final newer = makeLog(
          type: NotificationLogModel.typeExpiryDay,
          userId: 'u-1',
          scheduledAt: baseNow.subtract(const Duration(minutes: 10)),
        );
        final exactNow = makeLog(
          type: NotificationLogModel.typeDailySummary,
          scheduledAt: baseNow,
        );
        final future = makeLog(
          type: NotificationLogModel.typePreExpiry,
          userId: 'u-2',
          scheduledAt: baseNow.add(const Duration(hours: 1)),
        );
        final dismissed = makeLog(
          type: NotificationLogModel.typeExpiryDay,
          userId: 'u-3',
          scheduledAt: baseNow.subtract(const Duration(hours: 2)),
          isDismissed: true,
        );

        for (final log in [older, newer, exactNow, future, dismissed]) {
          await dataSource.upsertLog(log);
        }

        final delivered = dataSource.getDeliveredLogs(baseNow);
        expect(delivered.map((l) => l.id).toList(), [
          exactNow.id,
          newer.id,
          older.id,
        ]);
      },
    );

    test(
      'deterministic upsert updates content without duplicates and preserves flags',
      () async {
        final original = makeLog(
          type: NotificationLogModel.typeDailySummary,
          scheduledAt: baseNow.subtract(const Duration(hours: 1)),
          notificationId: NotificationIdGenerator.dailySummaryId,
          body: '1 expiring, 0 expired',
          isRead: true,
        );
        await dataSource.upsertLog(original);

        final updated = makeLog(
          type: NotificationLogModel.typeDailySummary,
          scheduledAt: baseNow.subtract(const Duration(minutes: 30)),
          notificationId: NotificationIdGenerator.dailySummaryId,
          body: '2 expiring, 1 expired',
          isRead: false,
        );
        await dataSource.upsertLog(updated);

        expect(box.length, 1);
        final stored = box.get(original.id)!;
        expect(stored.body, '2 expiring, 1 expired');
        expect(stored.isRead, isTrue);
      },
    );

    test(
      'deletePendingForUser deletes only future logs for that user',
      () async {
        final deliveredU1 = makeLog(
          type: NotificationLogModel.typePreExpiry,
          userId: 'u-1',
          scheduledAt: baseNow.subtract(const Duration(days: 1)),
        );
        final pendingU1 = makeLog(
          type: NotificationLogModel.typeExpiryDay,
          userId: 'u-1',
          scheduledAt: baseNow.add(const Duration(days: 2)),
        );
        final pendingU2 = makeLog(
          type: NotificationLogModel.typeExpiryDay,
          userId: 'u-2',
          scheduledAt: baseNow.add(const Duration(days: 2)),
        );

        await dataSource.upsertLog(deliveredU1);
        await dataSource.upsertLog(pendingU1);
        await dataSource.upsertLog(pendingU2);

        await dataSource.deletePendingForUser('u-1', baseNow);

        expect(box.containsKey(deliveredU1.id), isTrue);
        expect(box.containsKey(pendingU1.id), isFalse);
        expect(box.containsKey(pendingU2.id), isTrue);
      },
    );

    test(
      'markAsRead, markAllAsRead, dismiss, clearAll, and pruneOldLogs work',
      () async {
        final a = makeLog(
          type: NotificationLogModel.typePreExpiry,
          userId: 'u-a',
          scheduledAt: baseNow.subtract(const Duration(hours: 2)),
        );
        final b = makeLog(
          type: NotificationLogModel.typeExpiryDay,
          userId: 'u-b',
          scheduledAt: baseNow.subtract(const Duration(hours: 1)),
        );
        final oldLog = makeLog(
          type: NotificationLogModel.typePreExpiry,
          userId: 'u-old',
          scheduledAt: baseNow.subtract(const Duration(days: 75)),
        );
        final futureLog = makeLog(
          type: NotificationLogModel.typeExpiryDay,
          userId: 'u-future',
          scheduledAt: baseNow.add(const Duration(days: 3)),
        );

        for (final log in [a, b, oldLog, futureLog]) {
          await dataSource.upsertLog(log);
        }

        await dataSource.markAsRead(a.id);
        expect(box.get(a.id)!.isRead, isTrue);
        expect(box.get(b.id)!.isRead, isFalse);

        await dataSource.markAllAsRead(baseNow);
        expect(box.get(b.id)!.isRead, isTrue);
        expect(box.get(futureLog.id)!.isRead, isFalse);

        await dataSource.dismiss(a.id);
        expect(
          dataSource.getDeliveredLogs(baseNow).map((l) => l.id),
          isNot(contains(a.id)),
        );

        await dataSource.clearAll(baseNow);
        expect(dataSource.getDeliveredLogs(baseNow), isEmpty);
        expect(box.containsKey(futureLog.id), isTrue);

        await dataSource.pruneOldLogs(maxAgeDays: 60, nowUtc: baseNow);
        expect(box.containsKey(oldLog.id), isFalse);
        expect(box.containsKey(futureLog.id), isTrue);
      },
    );

    test(
      'markMatchingDeliveredAsRead marks matching notificationId or userId',
      () async {
        final log = makeLog(
          type: NotificationLogModel.typePreExpiry,
          userId: 'u-tap',
          notificationId: NotificationIdGenerator.reminderId('u-tap'),
          scheduledAt: baseNow.subtract(const Duration(minutes: 5)),
        );
        await dataSource.upsertLog(log);

        await dataSource.markMatchingDeliveredAsRead(
          notificationId: log.notificationId,
          nowUtc: baseNow,
        );
        expect(box.get(log.id)!.isRead, isTrue);
      },
    );
  });

  group('NotificationCenterCubit', () {
    test(
      'tracks unreadCount, filters, marks read, dismisses, and clears',
      () async {
        final cubit = NotificationCenterCubit(
          logDataSource: dataSource,
          nowProvider: () => baseNow,
        );
        addTearDown(cubit.close);

        final log1 = makeLog(
          type: NotificationLogModel.typePreExpiry,
          userId: 'u-1',
          scheduledAt: baseNow.subtract(const Duration(hours: 3)),
        );
        final log2 = makeLog(
          type: NotificationLogModel.typeExpiryDay,
          userId: 'u-2',
          scheduledAt: baseNow.subtract(const Duration(hours: 1)),
        );
        await dataSource.upsertLog(log1);
        await dataSource.upsertLog(log2);

        cubit.loadNotifications();
        expect(cubit.unreadCount, 2);
        expect(cubit.state.filteredLogs.length, 2);

        await cubit.markAsRead(log1.id);
        expect(cubit.unreadCount, 1);

        cubit.setFilter(NotificationFilter.unread);
        expect(cubit.state.filteredLogs.map((l) => l.id).toList(), [log2.id]);

        await cubit.markAllAsRead();
        expect(cubit.unreadCount, 0);
        expect(cubit.state.filteredLogs, isEmpty);

        cubit.setFilter(NotificationFilter.all);
        await cubit.dismissNotification(log1.id);
        expect(cubit.state.logs.map((l) => l.id).toList(), [log2.id]);

        await cubit.clearAll();
        expect(cubit.state.logs, isEmpty);
        expect(cubit.unreadCount, 0);
      },
    );
  });

  group('StoreUserUseCase logging integration', () {
    test(
      'logs scheduled reminders and removes pending logs on cancelForUser',
      () async {
        final fakeNow = tz.TZDateTime(tz.local, 2026, 12, 19, 8, 0);
        final useCase = StoreUserUseCase(
          repo: _FakeUserRepo(),
          notificationService: _NoopNotificationService(),
          logDataSource: dataSource,
          getReminderTime: () async => (hour: 9, minute: 0),
          getDailySummaryEnabled: () async => true,
          getL10n: () => lookupAppLocalizations(const Locale('en')),
          nowProvider: () => fakeNow,
        );

        final user = UserModel(
          id: 'u-sched',
          name: 'Tariq',
          startDate: DateTime(2026, 12, 19),
          phone: '01000000000',
          intervalTime: Intervals.month,
          price: 300,
          version: 0,
        );

        await useCase.call(user: user);
        expect(box.values.where((l) => l.userId == 'u-sched').length, 2);

        await useCase.syncDailySummary([
          UserModel(
            id: 'u-exp',
            name: 'Expired',
            startDate: DateTime(2026, 10, 1),
            phone: '01000000001',
            intervalTime: Intervals.month,
            price: 300,
            version: 0,
          ),
        ]);
        expect(
          box.values.any(
            (l) => l.type == NotificationLogModel.typeDailySummary,
          ),
          isTrue,
        );

        await useCase.cancelForUser('u-sched');
        expect(box.values.where((l) => l.userId == 'u-sched'), isEmpty);
      },
    );
  });
}
