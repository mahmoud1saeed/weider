import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:weider/core/apis_helper/api_generic.dart';
import 'package:weider/core/apis_helper/dio_generic.dart';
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
import '../../features/user/data/data_sources/user_remote_data_source.dart';
import '../constants/typedefs/type_defs.dart';
import '../services/cloudinary_service.dart';
import '../services/firebase_firestore_service.dart';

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

  sl.registerLazySingleton<DioGeneric>(
    () => ApiGeneric(dio: Dio(), dioInterceptors: []),
  );
}

void _initServices() {
  sl.registerLazySingleton<NotificationService>(
    () => LocalNotificationAdapter(),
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

  sl.registerLazySingleton<CloudinaryService>(
    () => CloudinaryService(dio: sl<DioGeneric>()),
  );

  sl.registerLazySingleton<FirebaseFirestore>(() => FirebaseFirestore.instance);
  sl.registerLazySingleton<FirebaseFirestoreService>(
    () => FirebaseFirestoreService(firestore: sl<FirebaseFirestore>()),
  );
}

void _initDataSources() {
  sl.registerLazySingleton<UserLocalDataSource>(
    () => UserLocalDataSource(box: sl<UserBox>()),
  );

  sl.registerLazySingleton<FileDataSource>(
    () => FileDataSource(
      exportService: sl<ExportService>(),
      importService: sl<ImportService>(),
    ),
  );

  sl.registerLazySingleton<UserDataSourceWithFirestore>(
    () => UserDataSourceWithFirestore(
      cloudinaryService: sl<CloudinaryService>(),
      fireStoreService: sl<FirebaseFirestoreService>(), localDataSource: sl<UserLocalDataSource>(),
    ),
  );
}

void _initRepos() {
  sl.registerLazySingleton<UserRepoInterface>(
    () => UserRepoImpl(
      local: sl<UserLocalDataSource>(),
      firestore: sl<UserDataSourceWithFirestore>(),
    ),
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
    () => StoreUserUseCase(repo: sl(), notificationService: sl()),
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
  sl.registerFactory<LocaleCubit>(() => LocaleCubit());

  sl.registerFactoryParam<UserFormCubit, UserFormDto, void>(
    (userFromDto, _) => UserFormCubit(userFromDto),
  );
}
