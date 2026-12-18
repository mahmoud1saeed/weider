import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:weider/core/helpers/app_logger.dart';
import 'package:weider/features/user/presentation/controllers/user_cubit/user_cubit.dart';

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

    if (change.currentState is UserState) {
      final currState = change.currentState as UserState;
      final nextState = change.nextState as UserState;
      AppLogger.log(
        action: LogAction.change,
        tag: bloc.runtimeType.toString(),
        message:
            """
from: ${currState.actions.toString()}
to:   ${nextState.actions.toString()}""",
      );
    } else {
      AppLogger.log(
        action: LogAction.change,
        tag: bloc.runtimeType.toString(),
        message:
            "from: ${change.currentState.toString()}\nto ${change.nextState.toString()}",
      );
    }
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
}
