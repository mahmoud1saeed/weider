import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:weider/core/helpers/app_logger.dart';

import '../features/user/data/models/user_model/user_model.dart';
import '../features/user/presentation/controllers/user_cubit/user_cubit.dart';

// Import the file that contains UserState / UserModel / ActionType.
// Adjust this import to your project structure.
// import 'package:weider/features/user/presentation/cubit/user_cubit.dart';

class CubitObserver extends BlocObserver {
  // =========================================================
  // LIFECYCLE
  // =========================================================

  @override
  void onCreate(BlocBase bloc) {
    super.onCreate(bloc);

    AppLogger.log(
      action: LogAction.create,
      tag: bloc.runtimeType.toString(),
      message: 'Cubit/Bloc Created',
    );
  }

  @override
  void onClose(BlocBase bloc) {
    AppLogger.log(
      action: LogAction.closed,
      tag: bloc.runtimeType.toString(),
      message: 'Cubit/Bloc Closed',
    );

    super.onClose(bloc);
  }

  // =========================================================
  // EVENTS
  // =========================================================

  @override
  void onEvent(Bloc bloc, Object? event) {
    super.onEvent(bloc, event);

    AppLogger.log(
      action: LogAction.emit,
      tag: bloc.runtimeType.toString(),
      message:
          'EVENT: ${event.runtimeType}\n'
          'DATA: $event',
    );
  }

  // =========================================================
  // TRANSITIONS
  // =========================================================

  @override
  void onTransition(Bloc bloc, Transition transition) {
    super.onTransition(bloc, transition);

    AppLogger.log(
      action: LogAction.change,
      tag: bloc.runtimeType.toString(),
      message:
          'TRANSITION\n'
          '${transition.currentState.runtimeType}'
          ' → '
          '${transition.nextState.runtimeType}\n'
          'EVENT: ${transition.event.runtimeType}',
    );
  }

  // =========================================================
  // STATE CHANGES
  // =========================================================

  @override
  void onChange(BlocBase bloc, Change change) {
    super.onChange(bloc, change);

    _logStateDiff(
      bloc.runtimeType.toString(),
      change.currentState,
      change.nextState,
    );
  }

  // =========================================================
  // ERRORS
  // =========================================================

  @override
  void onError(BlocBase bloc, Object error, StackTrace stackTrace) {
    AppLogger.exception(
      tag: bloc.runtimeType.toString(),
      error: error,
      stackTrace: stackTrace,
    );

    super.onError(bloc, error, stackTrace);
  }

  // =========================================================
  // STATE DIFF
  // =========================================================

  void _logStateDiff(String tag, dynamic oldState, dynamic newState) {
    // -------------------------------------------------------
    // USER STATE
    // -------------------------------------------------------

    if (oldState is UserState && newState is UserState) {
      _diffUserState(tag, oldState, newState);

      return;
    }

    // -------------------------------------------------------
    // GENERIC EQUATABLE STATE
    // -------------------------------------------------------

    if (oldState is Equatable && newState is Equatable) {
      if (oldState == newState) {
        return;
      }

      _diffEquatable(tag, oldState, newState);
    }
  }

  // =========================================================
  // USER STATE DIFF
  // =========================================================

  void _diffUserState(String tag, UserState oldState, UserState newState) {
    final buffer = StringBuffer();

    // -------------------------------------------------------
    // USERS
    // -------------------------------------------------------

    _diffUsers(buffer, oldState.users, newState.users);

    // -------------------------------------------------------
    // ACTIONS
    // -------------------------------------------------------

    _diffActions(buffer, oldState.actions, newState.actions);

    // -------------------------------------------------------
    // NO CHANGES
    // -------------------------------------------------------

    if (buffer.isEmpty) {
      return;
    }

    AppLogger.log(
      action: LogAction.debug,
      tag: tag,
      message:
          'STATE CHANGED\n'
          '${buffer.toString()}',
    );
  }

  // =========================================================
  // USERS DIFF
  // =========================================================

  void _diffUsers(
    StringBuffer buffer,
    Map<String, UserModel> oldUsers,
    Map<String, UserModel> newUsers,
  ) {
    final oldIds = oldUsers.keys.toSet();
    final newIds = newUsers.keys.toSet();

    // -------------------------------------------------------
    // ADDED USERS
    // -------------------------------------------------------

    for (final id in newIds.difference(oldIds)) {
      final user = newUsers[id];

      buffer
        ..writeln('USER ADDED')
        ..writeln('  ID: $id')
        ..writeln('  VALUE: $user')
        ..writeln();
    }

    // -------------------------------------------------------
    // REMOVED USERS
    // -------------------------------------------------------

    for (final id in oldIds.difference(newIds)) {
      final user = oldUsers[id];

      buffer
        ..writeln('USER REMOVED')
        ..writeln('  ID: $id')
        ..writeln('  VALUE: $user')
        ..writeln();
    }

    // -------------------------------------------------------
    // UPDATED USERS
    // -------------------------------------------------------

    for (final id in oldIds.intersection(newIds)) {
      final oldUser = oldUsers[id];
      final newUser = newUsers[id];

      if (oldUser == null || newUser == null) {
        continue;
      }

      if (oldUser == newUser) {
        continue;
      }

      final userDiff = StringBuffer();

      _diffUser(userDiff, oldUser, newUser);

      if (userDiff.isEmpty) {
        continue;
      }

      buffer
        ..writeln('USER UPDATED')
        ..writeln('  ID: $id')
        ..write(userDiff)
        ..writeln();
    }
  }

  // =========================================================
  // USER MODEL DIFF
  // =========================================================

  void _diffUser(StringBuffer buffer, UserModel oldUser, UserModel newUser) {
    // -------------------------------------------------------
    // NAME
    // -------------------------------------------------------

    if (oldUser.name != newUser.name) {
      _writeChange(buffer, 'name', oldUser.name, newUser.name);
    }

    // -------------------------------------------------------
    // INTERVAL
    // -------------------------------------------------------

    if (oldUser.intervalTime != newUser.intervalTime) {
      _writeChange(
        buffer,
        'interval',
        oldUser.intervalTime,
        newUser.intervalTime,
      );
    }

    // -------------------------------------------------------
    // PRICE
    // -------------------------------------------------------

    if (oldUser.price != newUser.price) {
      _writeChange(buffer, 'price', oldUser.price, newUser.price);
    }

    // -------------------------------------------------------
    // PHONE
    // -------------------------------------------------------

    if (oldUser.phone != newUser.phone) {
      _writeChange(buffer, 'phone', oldUser.phone, newUser.phone);
    }

    // -------------------------------------------------------
    // START DATE
    // -------------------------------------------------------

    if (oldUser.startDate != newUser.startDate) {
      _writeChange(buffer, 'startDate', oldUser.startDate, newUser.startDate);
    }

    // -------------------------------------------------------
    // END DATE
    // -------------------------------------------------------

    if (oldUser.endDate != newUser.endDate) {
      _writeChange(buffer, 'endDate', oldUser.endDate, newUser.endDate);
    }

    // -------------------------------------------------------
    // NOTE
    // -------------------------------------------------------

    if (oldUser.note != newUser.note) {
      _writeChange(buffer, 'note', oldUser.note, newUser.note);
    }

    // -------------------------------------------------------
    // IMAGE
    // -------------------------------------------------------

    if (oldUser.imagePath != newUser.imagePath) {
      _writeChange(buffer, 'imagePath', oldUser.imagePath, newUser.imagePath);
    }

    // -------------------------------------------------------
    // UPDATED AT
    // -------------------------------------------------------

    if (oldUser.updatedAt != newUser.updatedAt) {
      _writeChange(buffer, 'updatedAt', oldUser.updatedAt, newUser.updatedAt);
    }
  }

  // =========================================================
  // ACTIONS DIFF
  // =========================================================

  void _diffActions(
    StringBuffer buffer,
    Map<ActionType, RequestState> oldActions,
    Map<ActionType, RequestState> newActions,
  ) {
    final keys = {...oldActions.keys, ...newActions.keys};

    for (final type in keys) {
      final oldAction = oldActions[type];
      final newAction = newActions[type];

      if (oldAction == newAction) {
        continue;
      }

      buffer
        ..writeln('ACTION UPDATED')
        ..writeln('  TYPE: ${type.name}');

      // -----------------------------------------------------
      // STATUS
      // -----------------------------------------------------

      final oldStatus = oldAction?.status.name ?? 'none';

      final newStatus = newAction?.status.name ?? 'none';

      if (oldStatus != newStatus) {
        _writeChange(buffer, 'status', oldStatus, newStatus, indent: '  ');
      }

      // -----------------------------------------------------
      // ERROR
      // -----------------------------------------------------

      if (oldAction?.error != newAction?.error) {
        _writeChange(
          buffer,
          'error',
          oldAction?.error,
          newAction?.error,
          indent: '  ',
        );
      }

      buffer.writeln();
    }
  }

  // =========================================================
  // GENERIC EQUATABLE DIFF
  // =========================================================

  void _diffEquatable(String tag, Equatable oldState, Equatable newState) {
    final oldProps = oldState.props;
    final newProps = newState.props;

    final maxLength = oldProps.length > newProps.length
        ? oldProps.length
        : newProps.length;

    final buffer = StringBuffer();

    for (var i = 0; i < maxLength; i++) {
      final oldValue = i < oldProps.length ? oldProps[i] : null;

      final newValue = i < newProps.length ? newProps[i] : null;

      if (oldValue == newValue) {
        continue;
      }

      buffer
        ..writeln('PROPERTY UPDATED')
        ..writeln('  INDEX: $i')
        ..writeln('  OLD: $oldValue')
        ..writeln('  NEW: $newValue')
        ..writeln();
    }

    if (buffer.isEmpty) {
      return;
    }

    AppLogger.log(
      action: LogAction.debug,
      tag: tag,
      message:
          'STATE CHANGED\n'
          '$buffer',
    );
  }

  // =========================================================
  // VALUE CHANGE
  // =========================================================

  void _writeChange(
    StringBuffer buffer,
    String field,
    dynamic oldValue,
    dynamic newValue, {
    String indent = '  ',
  }) {
    buffer.writeln(
      '$indent$field: '
      '${_formatValue(oldValue)}'
      ' → '
      '${_formatValue(newValue)}',
    );
  }

  // =========================================================
  // VALUE FORMAT
  // =========================================================

  String _formatValue(dynamic value) {
    if (value == null) {
      return 'null';
    }

    // Enums
    if (value is Enum) {
      return value.name;
    }

    return value.toString();
  }
}
