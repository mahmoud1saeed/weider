import 'package:fpdart/fpdart.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:weider/core/apis_helper/errors/app_error_model.dart';

import '../../../features/notifications/data/models/notification_log_model.dart';
import '../../../features/user/data/models/user_model/user_model.dart';
import '../../dtos/import_progress.dart';
import '../../exceptions.dart';

typedef UserBox = Box<UserModel>;
typedef NotificationLogBox = Box<NotificationLogModel>;

typedef OnProgress = void Function(ImportProgress progress);

typedef EitherUnitEx = Either<Unit, AppException>;
typedef EitherUnitErrModel = Either<Unit, AppErrorModel>;

typedef OnSaved<T> = void Function(T? value);

typedef OnChanged<T> = void Function(T value);
