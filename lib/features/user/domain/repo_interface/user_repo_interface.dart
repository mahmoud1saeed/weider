import 'package:weider/features/user/data/models/user_model/user_model.dart';

abstract class UserRepoInterface {
 
  Future<void> storeUser({required UserModel newUser});

  // Future<void> importUsers();

  ///* return {activeList, deactiveList}
  Future<List<UserModel>> getUsers();

  Future<List<UserModel>> filterUsers({required String? userName});

  Future<void> removeUser({required String userId});

}

