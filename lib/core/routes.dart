import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:weider/core/dependency_injection/di.dart';
import 'package:weider/core/extension/localization_on_string.dart';
import 'package:weider/features/cloud_backup/presentation/controllers/backup_cubit.dart';
import 'package:weider/features/cloud_backup/presentation/view/backup_settings_screen.dart';
import 'package:weider/features/me/me_screen.dart';
import 'package:weider/features/notifications/presentation/view/notification_center_screen.dart';
import 'package:weider/features/sync/presentation/controllers/sync_cubit/sync_cubit.dart';
import 'package:weider/features/sync/presentation/view/sync_screen.dart';
import 'package:weider/features/user/data/models/user_form_dto.dart';
import 'package:weider/features/user/data/models/user_model/user_model.dart';
import 'package:weider/features/user/presentation/view/finance_screen.dart';
import 'package:weider/features/user/presentation/view/home_screen.dart';
import 'package:weider/features/user/presentation/view/put_user_screen.dart';
import 'package:weider/features/user/presentation/view/user_info_screen.dart';

import '../features/user/presentation/controllers/user_form_cubit/user_form_cubit.dart';
import '../features/user/presentation/view/users_list_screen.dart';

class ScreensName {
  ScreensName._();

  static const String home = 'home';
  static const String putUser = 'addEditNewUser';
  static const String meInfo = 'meInfo';
  static const String userInfo = 'userInfo';
  static const String membersList = 'membersList';
  static const String sync = 'sync';
  static const String notifications = 'notifications';
  static const String finance = 'finance';
  static const String cloudBackup = 'cloudBackup';
}

Widget? _buildTopLevelScreen(String? name) {
  switch (name) {
    case ScreensName.home:
      return const HomeScreen();
    case ScreensName.meInfo:
      return const MeScreen();
    case ScreensName.sync:
      return BlocProvider<SyncCubit>(
        create: (_) => sl<SyncCubit>(),
        child: const SyncScreen(),
      );
    case ScreensName.notifications:
      return const NotificationCenterScreen();
    case ScreensName.finance:
      return const FinanceScreen();
    default:
      return null;
  }
}

Route<dynamic> buildTabRoute(String name, {Object? arguments}) {
  return PageRouteBuilder<dynamic>(
    settings: RouteSettings(name: name, arguments: arguments),
    transitionDuration: const Duration(milliseconds: 120),
    reverseTransitionDuration: const Duration(milliseconds: 80),
    pageBuilder: (context, animation, secondaryAnimation) =>
        _buildTopLevelScreen(name) ??
        Scaffold(body: Center(child: Text(context.l10n.pageNotFound))),
    transitionsBuilder: (context, animation, secondaryAnimation, child) =>
        FadeTransition(opacity: animation, child: child),
  );
}

Route<dynamic>? onGenerateRoute(RouteSettings settings) {
  final topLevelScreen = _buildTopLevelScreen(settings.name);
  if (topLevelScreen != null) {
    return MaterialPageRoute(
      settings: RouteSettings(
        name: settings.name,
        arguments: settings.arguments,
      ),
      builder: (_) => topLevelScreen,
    );
  }

  switch (settings.name) {
    case ScreensName.putUser:
      return MaterialPageRoute(
        settings: RouteSettings(
          name: ScreensName.putUser,

          arguments: settings.arguments,
        ),

        builder: (context) {
          final user = settings.arguments as UserModel?;
          return BlocProvider<UserFormCubit>(
            create: (context) => sl<UserFormCubit>(
              param1: user != null
                  ? UserFormDto.fromUserModel(user)
                  : UserFormDto(),
            ),
            child: PutUserScreen(userModel: user),
          );
        },
      );
    case ScreensName.userInfo:
      return MaterialPageRoute(
        settings: RouteSettings(
          name: ScreensName.userInfo,

          arguments: settings.arguments,
        ),

        builder: (context) {
          final userId = settings.arguments as String;
          return UserInfoScreen(userId: userId);
        },
      );
    case ScreensName.membersList:
      final initOption = settings.arguments as int;
      return MaterialPageRoute(
        traversalEdgeBehavior: TraversalEdgeBehavior.leaveFlutterView,
        directionalTraversalEdgeBehavior: TraversalEdgeBehavior.parentScope,
        allowSnapshotting: true,
        barrierDismissible: true,
        fullscreenDialog: true,
        maintainState: true,
        requestFocus: true,
        settings: RouteSettings(
          name: ScreensName.membersList,
          arguments: settings.arguments,
        ),
        builder: (context) => UsersListScreen(initOption: initOption),
      );
    case ScreensName.cloudBackup:
      return MaterialPageRoute(
        settings: RouteSettings(
          name: ScreensName.cloudBackup,
          arguments: settings.arguments,
        ),
        builder: (context) => BlocProvider<BackupCubit>(
          create: (_) => sl<BackupCubit>()..load(),
          child: const BackupSettingsScreen(),
        ),
      );

    default:
      return MaterialPageRoute(
        builder: (context) =>
            Scaffold(body: Center(child: Text(context.l10n.pageNotFound))),
      );
  }
}
