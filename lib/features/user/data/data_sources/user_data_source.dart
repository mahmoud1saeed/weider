import 'package:hive_flutter/hive_flutter.dart';
import 'package:weider/features/user/data/models/user_model/user_model.dart';

class UserLocalDataSource {
  final Box<UserModel> _box;
  // final Dio _dio;

  UserLocalDataSource({required Box<UserModel> box}) : _box = box;

  Future<void> importUsers({required List<UserModel> users}) async {
    final Map<String, UserModel> entries = {
      for (var user in users) user.id: user,
    };

    await _box.putAll(entries);
  }

Future<void> storeUser({required UserModel newUser}) async {
    final oldUser = _box.get(newUser.id);

    if (oldUser == null) {
      await _box.put(newUser.id, newUser);
      return;
    }

    if (!(oldUser.updatedAt!.isAfter(newUser.updatedAt!))) {
      await _box.put(newUser.id, newUser);
    }
  }

  List<UserModel> getUsers() {
    return _box.values.toList();
  }

  List<UserModel> filterUsers({required String userName}) {
    return _box.values.where((user) => user.name.contains(userName)).toList();
  }

  Future<void> removeUser({required String userId}) async {
    await _box.delete(userId);
  }

  // Future<void> syncUsers({required List<UserModel> users}) {

  //   final
  // }
}
