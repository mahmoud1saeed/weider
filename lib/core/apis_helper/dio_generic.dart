import 'package:dio/dio.dart';
import 'api_constants.dart';

abstract class DioGeneric {
  final Dio dio;
  final List<InterceptorsWrapper> dioInterceptors;

  DioGeneric({required this.dio, required this.dioInterceptors}) {
    dio.options.baseUrl = ApiConstants.baseUrl;
    dio.options.connectTimeout = const Duration(seconds: 30);
    dio.options.receiveTimeout = const Duration(seconds: 30);
    dio.options.responseType = ResponseType.json;
    dio.interceptors.addAll(dioInterceptors);
  }

  Future<Response<T>> get<T>(
    String path, {
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
    Object? data,
    ProgressCallback? onReceiveProgress,
  }) {
    throw UnsupportedError("Get not implemented for dio generic");
  }

  Future<Response<T>> post<T>(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
    ProgressCallback? onSendProgress,
  }) {
    throw UnsupportedError("Post not implemented for dio generic");
  }

  Future<Response<T>> put<T>(
    String path, {
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
    Object? data
  }) {
    throw UnsupportedError("Put not implemented for this client");
  }

  Future<Response<T>> delete<T>(
    String path, {
    Map<String, dynamic>? queryParameters,
    Options? options,
    Object? data,
    CancelToken? cancelToken,
  }) {
    throw UnsupportedError("Delete not implemented for this client");
  }

    Future<Response<T>> patch<T>(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
    ProgressCallback? onSendProgress,
  }) {
    throw UnsupportedError("Patch not implemented for dio generic");
  }
}
