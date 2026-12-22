import 'dart:ui';

import 'package:fpdart/fpdart.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:weider/core/apis_helper/errors/app_error_model.dart';
import 'package:weider/core/extension/extension_on_date_time.dart';
import 'package:weider/core/managers/shared_pref_manager.dart';
import 'package:weider/core/utils/at_time_notify.dart';
import 'package:weider/features/notifications/data/data_sources/notification_log_local_data_source.dart';
import 'package:weider/features/notifications/data/models/notification_log_model.dart';
import 'package:weider/features/notifications/data/notification_schedule_logger.dart';
import 'package:weider/features/user/data/models/user_model/user_model.dart';
import 'package:weider/features/user/domain/repo_interface/user_repo_interface.dart';
import 'package:weider/features/user/domain/services/notifications/notification_request.dart';
import 'package:weider/features/user/domain/services/notifications/notification_service.dart';
import 'package:weider/l10n/app_localizations.dart';

import '../../../../core/services/notification_generator.dart';

typedef ReminderTimeProvider = Future<({int hour, int minute})> Function();
typedef DailySummaryEnabledProvider = Future<bool> Function();
typedef LocalizationsProvider = AppLocalizations Function();
typedef NowProvider = tz.TZDateTime Function();

class StoreUserUseCase {
  static const int reminderLeadDays = 2;

  final UserRepoInterface _repo;
  final NotificationService _notificationService;
  final NotificationLogLocalDataSource? _logDataSource;
  final ReminderTimeProvider _getReminderTime;
  final DailySummaryEnabledProvider _getDailySummaryEnabled;
  final LocalizationsProvider _getL10n;
  final NowProvider _now;

  StoreUserUseCase({
    required UserRepoInterface repo,
    required NotificationService notificationService,
    NotificationLogLocalDataSource? logDataSource,
    ReminderTimeProvider? getReminderTime,
    DailySummaryEnabledProvider? getDailySummaryEnabled,
    LocalizationsProvider? getL10n,
    NowProvider? nowProvider,
  }) : _repo = repo,
       _notificationService = notificationService,
       _logDataSource = logDataSource,
       _getReminderTime = getReminderTime ?? SharedPrefManager.getReminderTime,
       _getDailySummaryEnabled =
           getDailySummaryEnabled ?? SharedPrefManager.getDailySummaryEnabled,
       _getL10n = getL10n ?? (() => lookupAppLocalizations(const Locale('ar'))),
       _now = nowProvider ?? (() => tz.TZDateTime.now(tz.local));

  Future<Either<AppErrorModel, Unit>> call({required UserModel user}) async {
    final storeResult = await _repo.storeUser(newUser: user);
    if (storeResult.isLeft()) {
      return storeResult;
    }

    await scheduleForUser(user);
    return right(unit);
  }

  Future<void> scheduleForUser(UserModel user) async {
    final int reminderId = NotificationIdGenerator.reminderId(user.id);
    final int expiredId = NotificationIdGenerator.expiredId(user.id);

    await cancelForUser(user.id);

    final reminderTime = await _getReminderTime();
    final l10n = _getL10n();
    final now = _now();

    final alarmDate = user.endDate.subtract(
      const Duration(days: reminderLeadDays),
    );
    final reminderScheduleDate = atTime(
      alarmDate,
      reminderTime.hour,
      reminderTime.minute,
    );
    final expiredScheduleDate = atTime(
      user.endDate,
      reminderTime.hour,
      reminderTime.minute,
    );

    final reminder = NotificationRequest(
      id: reminderId,
      title: l10n.subscriptionReminderTitle,
      body: l10n.subscriptionReminderBody(user.name, reminderLeadDays),
      scheduleDate: reminderScheduleDate,
      payload: user.id,
    );
    final expired = NotificationRequest(
      id: expiredId,
      title: l10n.subscriptionExpiredTitle,
      body: l10n.subscriptionExpiredBody(user.name),
      scheduleDate: expiredScheduleDate,
      payload: user.id,
    );
    if (!user.isActive) {
      await _notificationService.showNow(request: expired);
      await upsertNotificationLog(
        logDataSource: _logDataSource,
        request: expired,
        type: NotificationLogModel.typeExpiryDay,
        scheduledAt: now,
        userId: user.id,
      );
      return;
    }
    if (reminderScheduleDate.isAfter(now)) {
      await scheduleAndLogNotification(
        service: _notificationService,
        logDataSource: _logDataSource,
        request: reminder,
        type: NotificationLogModel.typePreExpiry,
        userId: user.id,
      );
    }
    if (expiredScheduleDate.isAfter(now)) {
      await scheduleAndLogNotification(
        service: _notificationService,
        logDataSource: _logDataSource,
        request: expired,
        type: NotificationLogModel.typeExpiryDay,
        userId: user.id,
      );
    }
  }

  Future<void> cancelForUser(String userId) async {
    await Future.wait([
      _notificationService.cancel(
        notificationId: NotificationIdGenerator.reminderId(userId),
      ),
      _notificationService.cancel(
        notificationId: NotificationIdGenerator.expiredId(userId),
      ),
      if (_logDataSource != null)
        _logDataSource.deletePendingForUser(userId, _now().toUtc()),
    ]);
  }

  Future<void> syncDailySummary(Iterable<UserModel> users) async {
    if (!await _getDailySummaryEnabled()) {
      await _notificationService.cancel(
        notificationId: NotificationIdGenerator.dailySummaryId,
      );
      return;
    }
    int expiringCount = 0;
    int expiredCount = 0;
    for (final user in users) {
      if (!user.isActive) {
        expiredCount++;
      } else if (user.endDate.expireDay <= reminderLeadDays) {
        expiringCount++;
      }
    }
    if (expiringCount == 0 && expiredCount == 0) {
      await _notificationService.cancel(
        notificationId: NotificationIdGenerator.dailySummaryId,
      );
      return;
    }
    final reminderTime = await _getReminderTime();
    final l10n = _getL10n();
    final scheduleDate = nextDailyOccurrence(
      reminderTime.hour,
      reminderTime.minute,
      now: _now(),
    );
    final summaryRequest = NotificationRequest(
      id: NotificationIdGenerator.dailySummaryId,
      title: l10n.dailySummaryTitle,
      body: l10n.dailySummaryBody(expiringCount, expiredCount),
      scheduleDate: scheduleDate,
      repeatDaily: true,
    );
    await _notificationService.cancel(
      notificationId: NotificationIdGenerator.dailySummaryId,
    );
    await scheduleAndLogNotification(
      service: _notificationService,
      logDataSource: _logDataSource,
      request: summaryRequest,
      type: NotificationLogModel.typeDailySummary,
    );
  }

  Future<void> rescheduleAll(Iterable<UserModel> users) async {
    for (final user in users) {
      if (user.isActive) {
        await scheduleForUser(user);
      } else {
        await cancelForUser(user.id);
      }
    }
    await syncDailySummary(users);
  }
}
