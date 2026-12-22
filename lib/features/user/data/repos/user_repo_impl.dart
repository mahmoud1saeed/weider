import 'package:fpdart/fpdart.dart';
import 'package:weider/core/apis_helper/errors/app_error_model.dart';
import 'package:weider/features/user/data/data_sources/user_local_data_source.dart';
import 'package:weider/features/user/domain/repo_interface/user_repo_interface.dart';

import '../models/user_model/user_model.dart';

class UserRepoImpl extends UserRepoInterface {
  final UserLocalDataSource _local;

  UserRepoImpl({required UserLocalDataSource local}) : _local = local;

  @override
  Future<Either<AppErrorModel, Unit>> storeUser({
    required UserModel newUser,
  }) async {
    final res = await _local.storeUser(user: newUser);
    return res.mapLeft((a) => a.error);
  }

  @override
  Future<Either<AppErrorModel, List<UserModel>>> getUsers() async {
    final res = await _local.getAllUsers();
    return res.mapLeft((a) => a.error);
  }

  @override
  Future<Either<AppErrorModel, Unit>> removeUser({
    required String userId,
  }) async {
    final res = await _local.removeOneUser(userId);
    return res.mapLeft((a) => a.error);
  }
}
