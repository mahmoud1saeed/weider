import 'package:dio/dio.dart';
import 'package:fpdart/fpdart.dart';
import 'package:weider/core/apis_helper/api_constants.dart';
import 'package:weider/core/apis_helper/dio_generic.dart';
import 'package:weider/features/user/data/models/user_model/user_model.dart';

import '../../../../core/apis_helper/errors/exceptions.dart';

class UserRemoteDataSource {
  final DioGeneric _dio;

  UserRemoteDataSource({required DioGeneric dio}) : _dio = dio;

  Future<Either<Unit, AppException>> storeUser({required UserModel user}) async {
    try {
      await _dio.post(EndPoints.user, data: user);

        return left(unit);
      
    } on DioException catch (e) {
      return right(e.toAppException());
    }
  }

    Future<Either<Unit, AppException>> storeUsers({required List<UserModel> users}) async {
    try {
      await _dio.post(EndPoints.user);

      return left(unit);
    } on DioException catch (e) {
      return right(e.toAppException());
    }
  }

  // getUsers();

  // removeUser({required String userId});
  // removeAll();
}
