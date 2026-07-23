// import 'dart:convert';
// import 'dart:io';

// import 'package:dio/dio.dart';

// // import '../../configs/auth_session_manager.dart';
// // import '../../dependency_injection/service_locator.dart';
// import '../api_constants.dart';
// import 'package:graduation_project/core/common/helpers/app_logger.dart';

// /// Intercepts every Dio request/response to:
// ///   1. Attach a Bearer token to outgoing requests.
// ///   2. Refresh the access token on 401 and retry the original request.
// ///   3. Queue concurrent 401 failures so only one refresh call is made.
// class RefreshTokenInterceptor extends InterceptorsWrapper {
//   // ── Dependencies ──────────────────────────────────────────────────────────

//   final AuthSessionManager _session;

//   // ── Refresh state ─────────────────────────────────────────────────────────

//   /// Guards against launching multiple simultaneous refresh calls.
//   Future<bool>? _ongoingRefresh;

//   // ── Constructor ───────────────────────────────────────────────────────────

//   RefreshTokenInterceptor(this._session);

//   // ── Request ───────────────────────────────────────────────────────────────

//   @override
//   Future<void> onRequest(
//     RequestOptions options,
//     RequestInterceptorHandler handler,
//   ) async {
//     final token = await _session.getTokenModel();
//     if (token != null) {
//       options.headers['Authorization'] = 'Bearer ${token.accessToken}';
//     }
//     AppLogger.request(options);
//     handler.next(options);
//   }

//   // ── Response ──────────────────────────────────────────────────────────────

//   @override
//   void onResponse(Response response, ResponseInterceptorHandler handler) {
//     AppLogger.response(response);
//     handler.next(response);
//   }

//   // ── Error ─────────────────────────────────────────────────────────────────

//   @override
//   Future<void> onError(DioException err, ErrorInterceptorHandler handler) async {
//     AppLogger.error(err);

//     // 1. Do not retry requests that have already been retried once.
//     if (_isRetry(err.requestOptions)) {
//       return handler.reject(err);
//     }

//     // 2. Surface network errors with a human-readable message.
//     if (_isNetworkError(err)) {
//       return handler.reject(
//         err.copyWith(message: 'Please check your internet connection.'),
//       );
//     }

//     // 3. Attempt token refresh on 401.
//     if (err.response?.statusCode == 401) {
//       await _handleUnauthorized(err, handler);
//       return;
//     }

//     handler.next(err);
//   }

//   // ── Private helpers ───────────────────────────────────────────────────────

//   bool _isRetry(RequestOptions options) => options.extra['__retried__'] == true;

//   bool _isNetworkError(DioException err) =>
//       err.type == DioExceptionType.connectionError ||
//       (err.type == DioExceptionType.unknown && err.error is SocketException);

//   /// Ensures only one refresh runs at a time. Concurrent 401s wait on the
//   /// same [_ongoingRefresh] future and then share the result.
//   Future<void> _handleUnauthorized(
//     DioException err,
//     ErrorInterceptorHandler handler,
//   ) async {
//     try {
//       _ongoingRefresh ??= _refreshToken().whenComplete(() {
//         _ongoingRefresh = null;
//       });

//       final refreshed = await _ongoingRefresh!;

//       if (refreshed) {
//         return handler.resolve(await _retry(err.requestOptions));
//       }

//       handler.reject(err);
//     } catch (e) {
//       _ongoingRefresh = null;
//       handler.reject(err);
//     }
//   }

//   // ── Token refresh ─────────────────────────────────────────────────────────

//   Future<bool> _refreshToken() async {
//     final tokenModel = await _session.getTokenModel();

//     if (tokenModel == null) {
//       await _session.clearSession();
//       return false;
//     }

//     try {
//       final response = await sl<Dio>(instanceName: 'refresh').post(
//         EndPoints.refreshTokenEndpoint,
//         options: Options(
//           headers: {'Authorization': 'Bearer ${tokenModel.refreshToken}'},
//         ),
//       );

//       AppLogger.response(response);

//       if (response.statusCode == 200 && response.data != null) {
//         final data = json.decode(response.data) as Map<String, dynamic>;
//         await _session.updateTokens(
//           accessToken: data['token'] as String,
//           refreshToken: data['refreshToken'] as String,
//         );
//         return true;
//       }
//     } catch (e) {
//       _log('_refreshToken failed: $e');
//     }

//     await _session.clearSession();
//     return false;
//   }

//   // ── Retry original request ────────────────────────────────────────────────

//   Future<Response<dynamic>> _retry(RequestOptions original) async {
//     final tokenModel = await _session.getTokenModel();
//     if (tokenModel == null) {
//       throw StateError('Cannot retry — no access token available.');
//     }

//     _log('Retrying ${original.method} ${original.baseUrl}${original.path}');

//     // Clone options cleanly rather than mutating the original.
//     final options = original.copyWith(
//       headers: {
//         ...original.headers,
//         'Authorization': 'Bearer ${tokenModel.accessToken}',
//       },
//       extra: {
//         ...original.extra,
//         '__retried__': true, // prevent infinite retry loop
//       },
//     );

//     return sl<Dio>().fetch(options);
//   }

//   // ── Logging ───────────────────────────────────────────────────────────────

//   void _log(String message) => AppLogger.log(
//     action: LogAction.error,
//     tag: 'RefreshTokenInterceptor',
//     message: message,
//   );
// }
