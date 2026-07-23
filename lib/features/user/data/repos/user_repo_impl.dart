import 'package:weider/features/user/data/data_sources/user_data_source.dart';
import 'package:weider/features/user/domain/repo_interface/user_repo_interface.dart';
import 'package:weider/features/user/domain/services/notification_service.dart';

import '../models/user_model/user_model.dart';

class UserRepoImpl extends UserRepoInterface {
  final UserLocalDataSource _local;
  final NotificationService _notificationService;
  UserRepoImpl({required UserLocalDataSource local, required NotificationService notificationService}) : _notificationService = notificationService, _local = local;

  @override
  Future<void> storeUser({required UserModel newUser}) async {
    await _local.storeUser(newUser: newUser);
    await _notificationService.scheduleUserNotifications(newUser);
  }

  ///* return {activeList, deactiveList}
  @override
  Future<List<UserModel>> getUsers() async {
    final allUsers = _local.getUsers();
    return allUsers;
    // return _seperateUsersState(allUsers);
  }

  @override
  Future<List<UserModel>> filterUsers({required String? userName}) async {
    final allUsers = userName != null
        ? _local.filterUsers(userName: userName)
        : await getUsers();
    return allUsers;
    // return _seperateUsersState(allUsers);
  }

  @override
  Future removeUser({required String userId}) async {
    await _local.removeUser(userId: userId);
  }

  // @override
  // Future<void> importUsers() async {
  //   final tempDir = await getTemporaryDirectory();
  //   final File csvFile = File('${tempDir.path}${FilesName.csvUsersFile}');

  //   final streamSub = await csvFile
  //       .openRead()
  //       .transform(Utf8Decoder())
  //       .transform(LineSplitter())
  //       .toList();

  //   List<UserModel> users = streamSub
  //       .skip(1)
  //       .map((e) => UserModel.fromCSVRow(e))
  //       .toList();

  //   _local.importUsers(users: users);
  // }
}
