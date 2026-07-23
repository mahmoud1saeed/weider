import 'package:flutter/material.dart';
import 'package:weider/core/extension/localization_on_string.dart';
import 'package:weider/features/me/me_screen.dart';
import 'package:weider/features/user/data/models/user_model/user_model.dart';
import 'package:weider/features/user/presentation/view/home_screen.dart';
import 'package:weider/features/user/presentation/view/put_user_screen.dart';
import 'package:weider/features/user/presentation/view/user_info_screen.dart';

import '../features/user/presentation/view/users_list_screen.dart';

class ScreensName {
  ScreensName._();

  static const String home = 'home';
  static const String addEditUser = 'addEditNewUser';
  static const String meInfo = 'meInfo';
  static const String userInfo = 'userInfo';
  static const String membersList = 'membersList';
}

Route<dynamic>? onGenerateRoute(RouteSettings settings) {
  switch (settings.name) {
    case ScreensName.home: // أو ScreensName.home.name

      return MaterialPageRoute(
        settings: RouteSettings(
          name: ScreensName.home,
          arguments: settings.arguments,
        ),
        builder: (context) => const HomeScreen(),
      );

    case ScreensName.addEditUser: // أو ScreensName.addNewUser.name
      return MaterialPageRoute(
        settings: RouteSettings(
          name: ScreensName.addEditUser,

          arguments: settings.arguments,
        ),

        builder: (context) {
          final user = settings.arguments as UserModel?;
          return PutUserScreen(userModel: user);
        },
      );
    case ScreensName.userInfo: // أو ScreensName.addNewUser.name
      return MaterialPageRoute(
        settings: RouteSettings(
          name: ScreensName.userInfo,

          arguments: settings.arguments,
        ),

        builder: (context) {
          final user = settings.arguments as UserModel;
          return UserInfoScreen(userModel: user);
        },
      );
    case ScreensName.meInfo: // أو ScreensName.addNewUser.name
      return MaterialPageRoute(
        settings: RouteSettings(
          name: ScreensName.meInfo,
          arguments: settings.arguments,
        ),
        builder: (context) => const MeScreen(),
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

    default:
      return MaterialPageRoute(
        builder: (context) =>
            Scaffold(body: Center(child: Text(context.l10n.pageNotFound))),
      );
  }
}
