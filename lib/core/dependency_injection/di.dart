import 'package:get_it/get_it.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:weider/features/app_update/data/services/apk_installer_service.dart';
import 'package:weider/features/app_update/data/services/github_update_service.dart';
import 'package:weider/features/app_update/presentation/controllers/update_cubit.dart';
import 'package:weider/features/cloud_backup/data/services/auto_backup_scheduler.dart';
import 'package:weider/features/cloud_backup/data/services/backup_archive_service.dart';
import 'package:weider/features/cloud_backup/data/services/backup_preferences_store.dart';
import 'package:weider/features/cloud_backup/data/services/google_drive_backup_service.dart';
import 'package:weider/features/cloud_backup/presentation/controllers/backup_cubit.dart';
import 'package:weider/features/notifications/data/data_sources/notification_log_local_data_source.dart';
import 'package:weider/features/notifications/data/models/notification_log_model.dart';
import 'package:weider/features/notifications/presentation/controllers/notification_center_cubit.dart';
import 'package:weider/features/sync/data/method_channel_nearby_transport.dart';
import 'package:weider/features/sync/data/sync_coordinator.dart';
import 'package:weider/features/sync/domain/repositories/nearby_transport.dart';
import 'package:weider/features/sync/presentation/controllers/sync_cubit/sync_cubit.dart';
import 'package:weider/l10n/app_localizations.dart';
import 'package:weider/core/managers/hive_manager.dart';
import 'package:weider/core/utils/locale_cubit.dart';
import 'package:weider/features/user/data/models/user_form_dto.dart';

import 'package:weider/features/user/data/models/user_model/user_model.dart';
import 'package:weider/features/user/data/repos/user_repo_impl.dart';
import 'package:weider/features/user/domain/repo_interface/user_repo_interface.dart';
import 'package:weider/features/user/domain/services/notifications/local_notification_adapter.dart';
import 'package:weider/features/user/domain/services/notifications/notification_service.dart';
import 'package:weider/features/user/domain/usecases/store_user_use_case.dart';

import 'package:weider/features/user/presentation/controllers/uesr_image/user_image_cubit.dart';
import 'package:weider/features/user/presentation/controllers/user_cubit/user_cubit.dart';
import 'package:weider/features/user/presentation/controllers/user_form_cubit/user_form_cubit.dart';

import '../../features/sharing_file/data/data_sources/file_data_source.dart';
import '../../features/sharing_file/data/repos/file_repo_impl.dart';
import '../../features/sharing_file/domain/repos/file_repo_interface.dart';
import '../../features/sharing_file/domain/use_cases/export_file_use_case.dart';
import '../../features/sharing_file/domain/use_cases/import_file_use_case.dart';
import '../../features/sharing_file/presentation/controllers/export_file/export_file_cubit.dart';
import '../../features/sharing_file/presentation/controllers/import_file/import_file_cubit.dart';
import '../../features/sharing_file/services/csv_service.dart';
import '../../features/sharing_file/services/export_service.dart';
import '../../features/sharing_file/services/import_service.dart';
import '../../features/sharing_file/services/share_service.dart';
import '../../features/sharing_file/services/zip_service.dart';
import '../../features/user/data/data_sources/user_local_data_source.dart';
import '../constants/typedefs/type_defs.dart';

GetIt sl = GetIt.I;

void initDI() {
  _initServices();
  _initSources();
  _initDataSources();
  sl.registerLazySingleton<ImportService>(
    () => ImportService(sl<UserLocalDataSource>()),
  );

  _initRepos();
  _initUseCases();
  _initControllers();
}

void _initSources() {
  UserBox userBox = Hive.box<UserModel>(Boxes.users.name);
  sl.registerSingleton<UserBox>(userBox);
  final notificationLogBox = Hive.box<NotificationLogModel>(
    HiveManager.notificationsBoxName,
  );
  sl.registerSingleton<NotificationLogBox>(notificationLogBox);
}

void _initServices() {
  sl.registerLazySingleton<NotificationService>(
    () => LocalNotificationAdapter(
      logDataSource: sl<NotificationLogLocalDataSource>(),
    ),
  );
  sl.registerLazySingleton<ShareService>(() => ShareService());
  sl.registerLazySingleton<ZipService>(() => ZipService());
  sl.registerLazySingleton<CsvService>(() => CsvService());
  sl.registerLazySingleton<ExportService>(
    () => ExportService(
      shareService: sl<ShareService>(),
      zipService: sl<ZipService>(),
      csvService: sl<CsvService>(),
    ),
  );
  sl.registerLazySingleton<NearbyTransport>(
    () => MethodChannelNearbyTransport(),
  );
  sl.registerLazySingleton<GitHubUpdateService>(() => GitHubUpdateService());
  sl.registerLazySingleton<ApkInstallerService>(() => ApkInstallerService());
  sl.registerLazySingleton<BackupPreferencesStore>(
    () => BackupPreferencesStore(),
  );
  sl.registerLazySingleton<BackupArchiveService>(
    () => BackupArchiveService(
      userBox: sl<UserBox>(),
      notificationLogBox: sl<NotificationLogBox>(),
    ),
  );
  sl.registerLazySingleton<GoogleDriveBackupService>(
    () => GoogleDriveBackupService(),
  );
  sl.registerLazySingleton<AutoBackupScheduler>(
    () => AutoBackupScheduler(
      preferencesStore: sl<BackupPreferencesStore>(),
      archiveService: sl<BackupArchiveService>(),
      driveService: sl<GoogleDriveBackupService>(),
    ),
  );
}

void _initDataSources() {
  sl.registerLazySingleton<UserLocalDataSource>(
    () => UserLocalDataSource(box: sl<UserBox>()),
  );
  sl.registerLazySingleton<NotificationLogLocalDataSource>(
    () => NotificationLogLocalDataSource(box: sl<NotificationLogBox>()),
  );

  sl.registerLazySingleton<FileDataSource>(
    () => FileDataSource(
      exportService: sl<ExportService>(),
      importService: sl<ImportService>(),
    ),
  );
}

void _initRepos() {
  sl.registerLazySingleton<UserRepoInterface>(
    () => UserRepoImpl(local: sl<UserLocalDataSource>()),
  );

  sl.registerLazySingleton<FileRepoInterface>(
    () => FileRepoImpl(dataSource: sl<FileDataSource>()),
  );
}

void _initUseCases() {
  sl.registerLazySingleton<ExportFileUseCase>(
    () => ExportFileUseCase(
      repo: sl<UserRepoInterface>(),
      fileRepo: sl<FileRepoInterface>(),
    ),
  );
  sl.registerLazySingleton<ImportFileUseCase>(
    () => ImportFileUseCase(fileRepo: sl<FileRepoInterface>()),
  );

  sl.registerLazySingleton<StoreUserUseCase>(
    () => StoreUserUseCase(
      repo: sl(),
      notificationService: sl(),
      logDataSource: sl<NotificationLogLocalDataSource>(),
      getL10n: () => lookupAppLocalizations(sl<LocaleCubit>().state),
    ),
  );
  sl.registerLazySingleton<SyncCoordinator>(
    () => SyncCoordinator(
      transport: sl<NearbyTransport>(),
      userLocalDataSource: sl<UserLocalDataSource>(),
    ),
  );
}

void _initControllers() {
  sl.registerFactory<UserImageCubit>(() => UserImageCubit());

  sl.registerFactory<UserCubit>(
    () => UserCubit(
      repo: sl<UserRepoInterface>(),
      storeUserUseCase: sl<StoreUserUseCase>(),
    ),
  );

  sl.registerFactory<ExportFileCubit>(
    () => ExportFileCubit(exportFileUseCase: sl<ExportFileUseCase>()),
  );
  sl.registerFactory<ImportFileCubit>(
    () => ImportFileCubit(usecase: sl<ImportFileUseCase>()),
  );
  sl.registerLazySingleton<LocaleCubit>(() => LocaleCubit());

  sl.registerFactoryParam<UserFormCubit, UserFormDto, void>(
    (userFromDto, _) => UserFormCubit(userFromDto),
  );
  sl.registerFactory<SyncCubit>(
    () => SyncCubit(
      transport: sl<NearbyTransport>(),
      coordinator: sl<SyncCoordinator>(),
    ),
  );
  sl.registerFactory<NotificationCenterCubit>(
    () => NotificationCenterCubit(
      logDataSource: sl<NotificationLogLocalDataSource>(),
    ),
  );
  sl.registerFactory<UpdateCubit>(
    () => UpdateCubit(
      updateService: sl<GitHubUpdateService>(),
      installerService: sl<ApkInstallerService>(),
    ),
  );
  sl.registerFactory<BackupCubit>(
    () => BackupCubit(
      preferencesStore: sl<BackupPreferencesStore>(),
      archiveService: sl<BackupArchiveService>(),
      driveService: sl<GoogleDriveBackupService>(),
    ),
  );
}
