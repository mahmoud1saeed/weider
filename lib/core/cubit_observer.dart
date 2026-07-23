import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:weider/core/helpers/app_logger.dart';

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
          'EVENT → ${event.runtimeType}'
          '\nDATA : $event',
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
          '${transition.currentState.runtimeType}'
          ' → '
          '${transition.nextState.runtimeType}'
          '\nEVENT : ${transition.event.runtimeType}',
    );
  }

  // =========================================================
  // STATE CHANGES
  // =========================================================
///* change has a state class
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
    if (oldState is Equatable && newState is Equatable && oldState == newState) {
      return;
    }

    final oldName = oldState.runtimeType.toString();

    final newName = newState.runtimeType.toString();

    AppLogger.log(
      action: LogAction.change,
      tag: tag,
      message: '$oldName → $newName',
    );

    // if(oldState is UserModel && newState is UserModel){
    //         _diffWithToString<UserModel>(tag, oldState, newState);
    // }
    // else if(oldState is UserState && newState is UserState){
    //         _diffWithToString<UserState>(tag, oldState, newState);
    // }
    // else if(oldState is RequestState && newState is RequestState){
    //         _diffWithToString<RequestState>(tag, oldState, newState);
    // }

    // Optional detailed props diff
    if (oldState is Equatable && newState is Equatable) {
      _diffEquatable(tag, oldState, newState);
    }
  }

  // =========================================================
  // EQUATABLE DIFF
  // =========================================================

  void _diffEquatable(String tag, Equatable oldState, Equatable newState) {
    final oldProps = oldState.props;
    final newProps = newState.props;

    final max = oldProps.length > newProps.length
        ? oldProps.length
        : newProps.length;

    for (int i = 0; i < max; i++) {
      final oldVal = i < oldProps.length ? oldProps[i] : null;

      final newVal = i < newProps.length ? newProps[i] : null;

      if (oldVal != newVal) {
        AppLogger.log(
          action: LogAction.debug,
          tag: tag,
          message:
              'prop[$i]'
              '\nOLD : $oldVal'
              '\nNEW : $newVal',
        );
      }
    }
  }
  // void _diffWithToString<T>(String tag, T oldState, T newState) {
  //   final oldVal = oldState.toString();
  //   final newVal = newState.toString();

  //   if (oldVal != newVal) {
  //     AppLogger.log(
  //       action: LogAction.debug,
  //       tag: tag,
  //       message:
  //           '\nOLD : \n$oldVal'
  //           '\nNEW : \n$newVal',
  //     );
  //   }
  // }
  
}
