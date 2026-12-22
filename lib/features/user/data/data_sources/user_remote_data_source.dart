import 'package:fpdart/fpdart.dart';
import 'package:weider/core/services/cloudinary_service.dart';
import 'package:weider/core/services/firebase_firestore_service.dart';
import 'package:weider/features/user/data/data_sources/user_local_data_source.dart';
import 'package:weider/features/user/data/models/user_model/user_model.dart';

import '../../../../core/exceptions.dart';

class UserDataSourceWithFirestore {
  final FirebaseFirestoreService fireStoreService;
  final CloudinaryService _cloudinaryService;
  final UserLocalDataSource _localDataSource;
  UserDataSourceWithFirestore({
    required this.fireStoreService,
    required CloudinaryService cloudinaryService,
    required UserLocalDataSource localDataSource,
  }) : _localDataSource = localDataSource,
       _cloudinaryService = cloudinaryService;

  Future<Either<AppException, Unit>> storeUser({required UserModel user}) async {
    try {
      String? imagePath;
      String? imagePublicId;

/// add user to cloudinary and get image info
      if (user.imageName != null && !user.isImageUploaded) {
        final response = await _cloudinaryService.uploadImage(user.imageName!);
        imagePath = response.secureUrl;
        imagePublicId = response.publicId;
      }

/// add image info to new user object
      final newUser = user.copyWith(
        imagePath: imagePath,
        imagePublicId: imagePublicId,
        isImageUploaded: true
      );
/// store new user with `image path` and `public id`
      await _localDataSource.storeUser(user: newUser);

      await fireStoreService.addOneUserToCollection(newUser);

      return right(unit);
    } catch (e) {
      if (e is AppException) {
        return left(e);
      }
      return left(e.toAppException());
    }
  }

  /// return failed users in right
  Future<Either<AppException, List<UserModel>>> storeUsers({
    required List<UserModel> users,
  }) async {
    final failedUsers = <UserModel>[];

    for (final user in users) {
      final result = await storeUser(user: user);

      if (result.isLeft()) {
        failedUsers.add(user);
      }
    }

    return right(failedUsers);
  }

  Future<Either<AppException, List<UserModel>>> getAllUsers() async {
    try {
      final users = await fireStoreService.getAllUsers();

      return right(users);
    } catch (e) {
      return left(e.toAppException());
    }
  }

  Future<Either<AppException, List<UserModel>>> getFilteredUsers({
    required String userName,
  }) async {
    try {
      final users = await fireStoreService.getFilteredUsers(userName);

      return right(users);
    } catch (e) {
      return left(e.toAppException());
    }
  }

  Future<Either<AppException, UserModel>> getOneUser(String userId) async {
    try {
      final user = await fireStoreService.getOneUser(userId);

      if (user == null) {
        return left(AppException.fromMessage('User Not Found'));
      }

      return right(user);
    } catch (e) {
      return left(e.toAppException());
    }
  }

  Future<Either<AppException, Unit>> removeAllUsers() async {
    try {
      await fireStoreService.removeAllUsers();

      return right(unit);
    } catch (e) {
      return left(e.toAppException());
    }
  }

  Future<Either<AppException, Unit>> removeOneUser(String userId) async {
    try {
      final user = await fireStoreService.removeOneUser(userId);

      if (user == null) {
        return left(AppException.fromMessage('User Not Found'));
      }

      return right(unit);
    } catch (e) {
      return left(e.toAppException());
    }
  }
}
