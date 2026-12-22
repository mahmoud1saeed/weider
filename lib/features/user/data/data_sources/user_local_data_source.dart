import 'package:fpdart/fpdart.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:weider/features/user/data/data_sources/user_data_source.dart';
import 'package:weider/features/user/data/models/user_model/user_model.dart';

import '../../../../core/exceptions.dart';

class UserLocalDataSource extends UserDataSource {
  final Box<UserModel> _box;
  // final Dio _dio;

  UserLocalDataSource({required Box<UserModel> box}) : _box = box;

  Future<void> importUsers({required List<UserModel> users}) async {}

  @override
  Future<Either<AppException, Unit>> storeUser({
    required UserModel user,
    bool preserveUpdatedAt = false,
  }) async {
    try {
      final candidate = preserveUpdatedAt
          ? user
          : user.copyWith(updatedAt: DateTime.now().toUtc());

      final oldUser = _box.get(candidate.id);
      if (oldUser == null) {
        await _box.put(candidate.id, candidate);
        return right(unit);
      }

      final oldUpdatedAt = oldUser.updatedAt?.toUtc();
      final newUpdatedAt = candidate.updatedAt?.toUtc();
      if (oldUpdatedAt == null ||
          newUpdatedAt == null ||
          !oldUpdatedAt.isAfter(newUpdatedAt)) {
        await _box.put(candidate.id, candidate);
      }
      return right(unit);
    } on Exception catch (e) {
      return left(e.toAppException());
    } on Error catch (e) {
      return left(e.toAppException());
    }
  }

  @override
  Future<Either<AppException, List<UserModel>>> getAllUsers() async {
    try {
      return Right(_box.values.where((user) => !user.isDeleted).toList());
    } on Error catch (e) {
      return Left(e.toAppException());
    } on Exception catch (e) {
      return Left(e.toAppException());
    }
  }

  @override
  Future<Either<AppException, List<UserModel>>>
  getAllUsersIncludingDeleted() async {
    try {
      return Right(_box.values.toList());
    } on Error catch (e) {
      return Left(e.toAppException());
    } on Exception catch (e) {
      return Left(e.toAppException());
    }
  }

  @override
  Future<Either<AppException, List<UserModel>>> getFilteredUsers({
    required String userName,
  }) async {
    try {
      final values = _box.values
          .where((user) => !user.isDeleted && user.name.contains(userName))
          .toList();
      return right(values);
    } on Exception catch (e) {
      return left(e.toAppException());
    } on Error catch (e) {
      return left(e.toAppException());
    }
  }

  @override
  Future<Either<AppException, UserModel?>> getOneUser(String userId) async {
    try {
      final user = _box.get(userId);
      if (user == null || user.isDeleted) {
        return right(null);
      }
      return right(user);
    } on Exception catch (e) {
      return left(e.toAppException());
    } on Error catch (e) {
      return left(e.toAppException());
    }
  }

  @override
  Future<Either<AppException, Unit>> removeAllUsers() async {
    try {
      await _box.clear();

      return right(unit);
    } on Exception catch (e) {
      return left(e.toAppException());
    } on Error catch (e) {
      return left(e.toAppException());
    }
  }

  @override
  Future<Either<AppException, Unit>> removeOneUser(String userId) async {
    try {
      final existing = _box.get(userId);
      if (existing == null) {
        return right(unit);
      }
      final nowUtc = DateTime.now().toUtc();
      final softDeleted = existing.copyWith(
        isDeleted: true,
        deletedAt: nowUtc,
        updatedAt: nowUtc,
      );
      await _box.put(userId, softDeleted);
      return right(unit);
    } on Exception catch (e) {
      return left(e.toAppException());
    } on Error catch (e) {
      return left(e.toAppException());
    }
  }

  @override
  Future<Either<AppException, Unit>> storeUsers({
    required List<UserModel> users,
    bool preserveUpdatedAt = false,
  }) async {
    final nowUtc = DateTime.now().toUtc();
    final Map<String, UserModel> entries = {
      for (var user in users)
        user.id: preserveUpdatedAt ? user : user.copyWith(updatedAt: nowUtc),
    };

    try {
      await _box.putAll(entries);
      return right(unit);
    } on Exception catch (e) {
      return left(e.toAppException());
    } on Error catch (e) {
      return left(e.toAppException());
    }
  }

  // Future<void> syncUsers({required List<UserModel> users}) {

  //   final
  // }
}
