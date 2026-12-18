import 'package:fpdart/fpdart.dart';
import 'package:weider/core/apis_helper/errors/app_error_model.dart';
import 'package:weider/features/user/data/models/user_model/user_model.dart';


abstract class UserRepoInterface {
 
  Future<Either<AppErrorModel, Unit>> storeUser({required UserModel newUser});

  Future<void> uploadUsers();

  Future<Either<AppErrorModel, List<UserModel>>> getUsers();

  // Future<List<UserModel>> filterUsers({required String? userName});

  Future<Either<AppErrorModel, Unit> > removeUser({required String userId});

}

