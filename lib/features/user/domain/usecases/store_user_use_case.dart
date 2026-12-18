import 'package:fpdart/fpdart.dart';
import 'package:weider/core/apis_helper/errors/app_error_model.dart';
import 'package:weider/core/utils/at_time_notify.dart';
import 'package:weider/features/user/domain/services/notifications/notification_request.dart';
import 'package:weider/features/user/data/models/user_model/user_model.dart';
import 'package:weider/features/user/domain/repo_interface/user_repo_interface.dart';
import 'package:weider/features/user/domain/services/notifications/notification_service.dart';

import '../../../../core/services/notification_generator.dart';

class StoreUserUseCase {
  final UserRepoInterface _repo;
  final NotificationService _notificationService;

  StoreUserUseCase({
    required UserRepoInterface repo,
    required NotificationService notificationService,
  }) : _repo = repo,
       _notificationService = notificationService;

  /// TODO (seperate notification content on usecase)
  ///
  /// store user in database
  ///
  /// remove notification for this user if exist
  ///
  /// schedule new notification for reminder
  Future<Either<AppErrorModel, Unit>> call({required UserModel user}) async {
    final storeResult = await _repo.storeUser(newUser: user);
    if (storeResult.isLeft()) {
      return storeResult;
    }

    int reminderId = NotificationIdGenerator.reminderId(user.id);
    int expiredId = NotificationIdGenerator.expiredId(user.id);

    await _cancelNotification(reminderId, expiredId);

    final now = DateTime.now();

    final alarmDate = user.endDate.subtract(const Duration(days: 3));

    final expiredDate = user.endDate.add(const Duration(days: 1));

    NotificationRequest reminder = NotificationRequest(
      id: reminderId,
      title: "\"${user.name}\" اقترب اشتراكه علي الانتهاء",
      body: "${user.endDate} ينتهي الاشتراك يوم",
      scheduleDate: atTime(alarmDate, 9),
      payload: user.id,
    );
    NotificationRequest expired = NotificationRequest(
      id: expiredId,
      title: "\"${user.name}\" انتهي اشتراكه",
      body: "قم بالتواصل معه لتجديد الاشتراك",
      scheduleDate: atTime(expiredDate, 9),
      payload: user.id,
    );

    if (!user.isActive) {
      await _notificationService.showNow(request: expired);
      return right(unit);
    }

    if (alarmDate.isAfter(now)) {
      await _notificationService.schedule(request: reminder);
    }

    await _notificationService.schedule(request: expired);
    return right(unit);
  }

  Future<void> _cancelNotification(int reminderId, int expiredId) async {
    await Future.wait([
      _notificationService.cancel(notificationId: reminderId),
      _notificationService.cancel(notificationId: expiredId),
    ]);
  }
}
