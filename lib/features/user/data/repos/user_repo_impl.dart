import 'dart:async';

import 'package:fpdart/fpdart.dart';
import 'package:weider/core/apis_helper/errors/app_error_model.dart';
import 'package:weider/core/apis_helper/errors/enums/error_source.dart';
import 'package:weider/features/user/data/data_sources/user_local_data_source.dart';
import 'package:weider/features/user/domain/repo_interface/user_repo_interface.dart';

import '../data_sources/user_remote_data_source.dart';
import '../models/user_model/user_model.dart';

class UserRepoImpl extends UserRepoInterface {
  final UserLocalDataSource _local;
  final UserDataSourceWithFirestore _firestore;
  UserRepoImpl({
    required UserLocalDataSource local,
    required UserDataSourceWithFirestore firestore,
  }) : _firestore = firestore,
       _local = local;

/// background methods
/// execute every time opened apps or when connection is available
@override
  Future<void> uploadUsers() async {
    final result = await _local.getAllUsers();

    final users = result
        .getRight()
        .match(() => <UserModel>[], (users) => users)
        .where((user) => !user.isUploaded)
        .toList();

/// prevent parallel upload for all users
/// don't put unawaited inside loop
    unawaited(_syncUsers(users));
  }

  Future<void> _syncUsers(Iterable<UserModel> users) async {
    for (final user in users) {
      await _syncUser(user);
    }
  }

  @override
  Future<Either<AppErrorModel, Unit>> storeUser({
    required UserModel newUser,
  }) async {
    /// store local - offline first
    final res = await _local.storeUser(user: newUser);

    unawaited(_syncUser(newUser));

    return res.mapLeft((a) => a.error);
  }

  Future<void> _syncUser(UserModel user) async {
    final res = await _firestore.storeUser(user: user);

    if (res.isRight()) {
      await _local.storeUser(user: user.isUpload(true));
      return;
    }

    final error = res.getLeft().match(() {}, (t) => t);

    if (error!.error.source == ErrorSource.cloudinary) {
      await _local.storeUser(user: user.isUpload(false));
    } else {
      await _local.storeUser(
        user: user.copyWith(isUserUploaded: false, isImageUploaded: true),
      );
    }
  }

  @override
  Future<Either<AppErrorModel, List<UserModel>>> getUsers() async {
    final res = await _local.getAllUsers();
    return res.mapLeft((a) => a.error);

    // return _seperateUsersState(allUsers);
  }

  // @override
  // Future<List<UserModel>> filterUsers({required String? userName}) async {
  //   final allUsers = userName != null
  //       ? _local.filterUsers(userName: userName)
  //       : await getUsers();
  //   return allUsers;
  //   // return _seperateUsersState(allUsers);
  // }

  @override
  Future<Either<AppErrorModel, Unit>> removeUser({
    required String userId,
  }) async {
    final res = await _local.removeOneUser(userId);
    return res.mapLeft((a) => a.error);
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
