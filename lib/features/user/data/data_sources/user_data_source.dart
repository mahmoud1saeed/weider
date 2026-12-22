import 'package:fpdart/fpdart.dart';

import '../../../../core/exceptions.dart';
import '../models/user_model/user_model.dart';

abstract class UserDataSource {
  Future<Either<AppException, Unit>> storeUser({
    required UserModel user,
    bool preserveUpdatedAt = false,
  });

  Future<Either<AppException, Unit>> storeUsers({
    required List<UserModel> users,
    bool preserveUpdatedAt = false,
  });

  Future<Either<AppException, List<UserModel?>>> getAllUsers();

  Future<Either<AppException, List<UserModel>>> getAllUsersIncludingDeleted();

  Future<Either<AppException, UserModel?>> getOneUser(String userId);

  Future<Either<AppException, List<UserModel?>>> getFilteredUsers({
    required String userName,
  });

  Future<Either<AppException, Unit>> removeOneUser(String userId);

  Future<Either<AppException, Unit>> removeAllUsers();
}
