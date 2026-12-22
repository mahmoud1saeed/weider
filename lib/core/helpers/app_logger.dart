import 'dart:convert';
import 'dart:developer' as developer;

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

enum LogAction {
  // CRUD
  create,
  read,
  update,
  delete,

  // General
  change,
  success,
  warning,
  error,
  info,
  debug,

  // Lifecycle
  init,
  dispose,
  closed,

  // Network
  request,
  response,
  retry,
  timeout,
  cancel,

  // Auth
  login,
  logout,
  refreshToken,
  unauthorized,

  // Cache / Storage
  cache,
  save,
  load,
  clear,

  // State Management
  emit,
  listen,

  // Navigation
  navigation,

  // Performance
  performance,

  // Realtime
  socketConnect,
  socketDisconnect,
  socketEvent,

  // Background
  sync,

  // Analytics
  track,

  // Security
  forbidden,
}

class AppLogger {
  static void log({
    required String message,
    LogAction action = LogAction.info,
    String? tag,
  }) {
    if (!kDebugMode) return;

    final icon = _icon(action);
    final color = _color(action);

    final time = DateTime.now().toIso8601String().substring(11, 19);

    if (kDebugMode) {
      developer.log(
        '\x1B[${color}m$time $icon ${tag != null ? "[$tag] " : ""}\n$message\x1B[0m',
      );
    }
  }

  static void request(RequestOptions o) {
    final id = DateTime.now().millisecondsSinceEpoch;

    o.extra['requestId'] = id;
    o.extra['startTime'] = DateTime.now();

    log(
      action: LogAction.request,
      tag: _green('API'),
      message:
          '${_red(o.method)} ${o.path}'
          '\nparameters: ${_json(o.queryParameters)}'
          '\ndata: ${_json(o.data)}',
    );
  }

  static void response(Response r) {
    final start = r.requestOptions.extra['startTime'] as DateTime?;

    final ms = start != null
        ? DateTime.now().difference(start).inMilliseconds
        : 0;

    log(
      action: LogAction.response,
      tag: _green('API'),
      message:
          '[${r.statusCode}] ${_red(r.requestOptions.method)} ${r.requestOptions.path} (${ms}ms)'
          '\ndata: ${_json(r.data)}',
    );
  }

  static void error(DioException e) {
    final start = e.requestOptions.extra['startTime'] as DateTime?;

    final ms = start != null
        ? DateTime.now().difference(start).inMilliseconds
        : 0;

    log(
      action: LogAction.error,
      tag: _green('API'),
      message:
          '[${e.response?.statusCode ?? 0}] '
          '${_red(e.requestOptions.method)} ${e.requestOptions.path} (${ms}ms)'
          '\nTYPE: ${e.type}'
          '\nMSG : ${e.message}'
          '\nRES : ${_json(e.response?.data)}',
    );
  }

  /// ============================
  /// EXCEPTION
  /// ============================

  static void exception({
    String? tag,
    required Object error,
    StackTrace? stackTrace,
  }) {
    log(
      action: LogAction.error,
      tag: tag ?? 'EXCEPTION',
      message:
          '${error.runtimeType}'
          '\n$error'
          '\n${stackTrace?.toString().split('\n').take(3).join('\n')}',
    );
  }

  /// ============================
  /// HELPERS
  /// ============================
  static String _red(String text) => '\x1B[31m$text\x1B[0m';
  static String _green(String text) => '\x1B[32m$text\x1B[0m';
  // static String _blue(String text) => '\x1B[34m$text\x1B[0m';
  // static String _reset(String text) => '\x1B[0m$text';
  static String _icon(LogAction action) {
    switch (action) {
      case LogAction.create:
        return '🆕';

      case LogAction.read:
        return '📖';

      case LogAction.update:
        return '✏️';

      case LogAction.delete:
        return '🗑';

      case LogAction.change:
        return '🔄';

      case LogAction.success:
        return '✅';

      case LogAction.warning:
        return '⚠️';

      case LogAction.error:
        return '❌';

      case LogAction.info:
        return 'ℹ️';

      case LogAction.debug:
        return '🐛';

      case LogAction.init:
        return '🚀';

      case LogAction.dispose:
      case LogAction.closed:
        return '🔒';

      case LogAction.request:
        return '📤';

      case LogAction.response:
        return '📥';

      case LogAction.retry:
        return '🔁';

      case LogAction.timeout:
        return '⏳';

      case LogAction.cancel:
        return '🚫';

      case LogAction.login:
        return '🔑';

      case LogAction.logout:
        return '👋';

      case LogAction.refreshToken:
        return '♻️';

      case LogAction.unauthorized:
        return '⛔';

      case LogAction.cache:
        return '📦';

      case LogAction.save:
        return '💾';

      case LogAction.load:
        return '📂';

      case LogAction.clear:
        return '🧹';

      case LogAction.emit:
        return '📡';

      case LogAction.listen:
        return '👂';

      case LogAction.navigation:
        return '🧭';

      case LogAction.performance:
        return '⚡';

      case LogAction.socketConnect:
        return '🔌';

      case LogAction.socketDisconnect:
        return '❎';

      case LogAction.socketEvent:
        return '📨';

      case LogAction.sync:
        return '🔄';

      case LogAction.track:
        return '📊';

      case LogAction.forbidden:
        return '🚷';
    }
  }

  static String _color(LogAction action) {
    switch (action) {
      case LogAction.delete:
      case LogAction.error:
      case LogAction.forbidden:
      case LogAction.unauthorized:
        return '31'; // Red

      case LogAction.warning:
      case LogAction.timeout:
        return '33'; // Yellow

      case LogAction.request:
      case LogAction.read:
      case LogAction.navigation:
        return '34'; // Blue

      case LogAction.response:
      case LogAction.success:
      case LogAction.create:
      case LogAction.login:
      case LogAction.socketConnect:
        return '32'; // Green

      case LogAction.update:
      case LogAction.change:
      case LogAction.sync:
      case LogAction.socketEvent:
        return '37'; // white

      case LogAction.retry:
      case LogAction.socketDisconnect:
        return '35'; // Purple

      case LogAction.cache:
      case LogAction.save:
      case LogAction.load:
      case LogAction.clear:
        return '90'; // Gray

      case LogAction.debug:
      case LogAction.info:
      case LogAction.emit:
      case LogAction.listen:
      case LogAction.track:
      case LogAction.performance:
        return '37'; // White

      case LogAction.init:
      case LogAction.dispose:
      case LogAction.closed:
      case LogAction.cancel:
      case LogAction.logout:
      case LogAction.refreshToken:
        return '95'; // Bright purple
    }
  }

  static String _json(dynamic data) {
    try {
      if (data == null) return '{}';
      if (data is FormData) {
        final map = <String, dynamic>{};

        // Regular fields
        for (final entry in data.fields) {
          map[entry.key] = entry.value;
        }

        // Files
        for (final entry in data.files) {
          final file = entry.value;
          map[entry.key] = {
            'filename': file.filename ?? 'unknown',
            'length': file.length,
            'contentType': file.contentType?.mimeType,
          };
        }

        return const JsonEncoder.withIndent('  ').convert(map);
      }
      dynamic process(dynamic value) {
        // Handle Map
        if (value is Map) {
          final map = Map<String, dynamic>.from(value);

          // Limit ONLY content list
          if (map['content'] is List) {
            final list = map['content'] as List;

            // take first 3 FULL objects (no modification inside)
            map['content'] = list.take(3).map((e) => _clone(e)).toList();
          }

          return map.map((key, val) {
            return MapEntry(key, process(val));
          });
        }

        // Handle List (normal case)
        if (value is List) {
          return value.map((e) => process(e)).toList();
        }

        return value;
      }

      final processed = process(data);

      return const JsonEncoder.withIndent('  ').convert(processed);
    } catch (_) {
      return data.toString();
    }
  }

  static dynamic _clone(dynamic value) {
    if (value is Map) {
      return Map<String, dynamic>.from(value);
    }
    if (value is List) {
      return List.from(value);
    }
    return value;
  }

  // static dynamic _deepCopy(dynamic value) {
  //   if (value is Map) {
  //     return Map<String, dynamic>.from(value);
  //   }
  //   if (value is List) {
  //     return List.from(value);
  //   }
  //   return value;
  // }
}
