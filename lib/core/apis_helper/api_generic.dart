import 'package:dio/dio.dart';

import 'dio_generic.dart';

class ApiGeneric extends DioGeneric {
  ApiGeneric({required super.dio, required super.dioInterceptors});

  @override
  Future<Response<T>> delete<T>(
    String path, {
    Map<String, dynamic>? queryParameters,
    Options? options,
    Object? data,
    CancelToken? cancelToken,
  }) async {
    return await dio.delete<T>(
      path,
      cancelToken: cancelToken,
      options: options,
      queryParameters: queryParameters,
      data: data,
    );
  }

  @override
  Future<Response<T>> get<T>(
    String path, {
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
    Object? data,
    ProgressCallback? onReceiveProgress,
  }) async {
    return await dio.get<T>(
      path,
      cancelToken: cancelToken,
      options: options,
      data: data,
      onReceiveProgress: onReceiveProgress,
      queryParameters: queryParameters,
    );
  }

  @override
  Future<Response<T>> post<T>(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
    ProgressCallback? onSendProgress,
  }) async {
    return await dio.post<T>(
      path,
      cancelToken: cancelToken,
      options: options,
      queryParameters: queryParameters,
      data: data,
      onSendProgress: onSendProgress,
    );
  }

  @override
  Future<Response<T>> put<T>(
    String path, {
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
    Object? data
  }) async {
    return await dio.put<T>(
      path,
      cancelToken: cancelToken,
      options: options,
      queryParameters: queryParameters,
      data: data
    );
  }

    @override
  Future<Response<T>> patch<T>(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
    ProgressCallback? onSendProgress,
  }) async {
    return await dio.patch<T>(
      path,
      cancelToken: cancelToken,
      options: options,
      queryParameters: queryParameters,
      data: data,
      onSendProgress: onSendProgress,
    );
  }
}
