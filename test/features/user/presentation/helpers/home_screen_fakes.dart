import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fpdart/fpdart.dart';
import 'package:weider/core/apis_helper/errors/app_error_model.dart';
import 'package:weider/core/constants/intervals/intervals.dart';
import 'package:weider/features/app_update/domain/entities/update_info.dart';
import 'package:weider/features/app_update/presentation/controllers/update_cubit.dart';
import 'package:weider/features/app_update/presentation/controllers/update_state.dart';
import 'package:weider/features/cloud_backup/data/services/auto_backup_scheduler.dart';
import 'package:weider/features/notifications/presentation/controllers/notification_center_cubit.dart';
import 'package:weider/features/notifications/presentation/controllers/notification_center_state.dart';
import 'package:weider/features/sharing_file/presentation/controllers/export_file/export_file_cubit.dart';
import 'package:weider/features/sharing_file/presentation/controllers/import_file/import_file_cubit.dart';
import 'package:weider/features/user/data/models/user_model/user_model.dart';
import 'package:weider/features/user/domain/repo_interface/user_repo_interface.dart';
import 'package:weider/features/user/domain/services/notifications/notification_request.dart';
import 'package:weider/features/user/domain/services/notifications/notification_service.dart';
import 'package:weider/features/user/domain/usecases/store_user_use_case.dart';
import 'package:weider/features/user/presentation/controllers/user_cubit/user_cubit.dart';

class FakeHomeUserRepo implements UserRepoInterface {
  FakeHomeUserRepo(this._users);

  final List<UserModel> _users;

  @override
  Future<Either<AppErrorModel, List<UserModel>>> getUsers() async =>
      right(List<UserModel>.of(_users));

  @override
  Future<Either<AppErrorModel, Unit>> storeUser({
    required UserModel newUser,
  }) async => right(unit);

  @override
  Future<Either<AppErrorModel, Unit>> removeUser({
    required String userId,
  }) async => right(unit);
}

class NoopNotificationService implements NotificationService {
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

class FakeUpdateCubit extends Cubit<UpdateState> implements UpdateCubit {
  FakeUpdateCubit() : super(const UpdateIdle());

  @override
  Future<String> getCurrentVersion() async => '0.0.0';

  @override
  Future<void> checkForUpdate({bool silent = false}) async {}

  @override
  Future<void> downloadAndInstall(UpdateInfo info) async {}

  @override
  Future<void> skipVersion(String version) async {}

  @override
  void dismiss() {}
}

class FakeExportFileCubit extends Cubit<ExportFileState>
    implements ExportFileCubit {
  FakeExportFileCubit() : super(ExportFileInitial());

  @override
  Future<void> exportZipFile() async {}
}

class FakeImportFileCubit extends Cubit<ImportFileState>
    implements ImportFileCubit {
  FakeImportFileCubit() : super(ImportFileInitial());

  @override
  Future<void> importZipFile({String? sharedFilePath}) async {}
}

class FakeNotificationCenterCubit extends Cubit<NotificationCenterState>
    implements NotificationCenterCubit {
  FakeNotificationCenterCubit() : super(const NotificationCenterState());

  @override
  int get unreadCount => state.unreadCount;

  @override
  void loadNotifications() {}

  @override
  void setFilter(NotificationFilter filter) {}

  @override
  Future<void> markAsRead(String id) async {}

  @override
  Future<void> markAllAsRead() async {}

  @override
  Future<void> dismissNotification(String id) async {}

  @override
  Future<void> clearAll() async {}
}

class FakeAutoBackupScheduler implements AutoBackupScheduler {
  @override
  Future<void> runIfDue() async {}
}

UserCubit createFakeUserCubit(List<UserModel> users) {
  final repo = FakeHomeUserRepo(users);
  return UserCubit(
    repo: repo,
    storeUserUseCase: StoreUserUseCase(
      repo: repo,
      notificationService: NoopNotificationService(),
      getReminderTime: () async => (hour: 9, minute: 0),
      getDailySummaryEnabled: () async => false,
    ),
    deleteImage: (_) async {},
    cleanupOrphanedImages: (_) async => 0,
  );
}

List<UserModel> sampleHomeUsers() {
  final now = DateTime.now();
  return [
    UserModel(
      id: 'u-1',
      name: 'أحمد علي',
      startDate: now.subtract(const Duration(days: 5)),
      phone: '01000000001',
      intervalTime: Intervals.month,
      price: 450,
      version: 1,
    ),
    UserModel(
      id: 'u-2',
      name: 'محمد حسن',
      startDate: now.subtract(const Duration(days: 60)),
      phone: '01000000002',
      intervalTime: Intervals.month,
      price: 999,
      version: 1,
    ),
  ];
}
