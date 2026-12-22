import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:weider/core/cubit_observer.dart';
import 'package:weider/core/dependency_injection/di.dart';
import 'package:weider/core/extension/locale_on_context.dart';
import 'package:weider/core/helpers/app_logger.dart';
import 'package:weider/core/routes.dart';
import 'package:weider/core/managers/image_manager.dart';
import 'package:weider/core/services/firebase_authentication_service.dart';
import 'package:weider/core/services/migration/migration_service.dart';
import 'package:weider/core/theme/app_theme.dart';
import 'package:weider/core/managers/hive_manager.dart';
import 'package:weider/core/utils/locale_cubit.dart';
import 'package:weider/features/user/domain/services/notifications/notification_service.dart';
import 'package:weider/features/user/presentation/controllers/user_cubit/user_cubit.dart';
import 'package:weider/l10n/app_localizations.dart';

import 'core/constants/language_enum.dart';
import 'features/sharing_file/presentation/controllers/import_file/import_file_cubit.dart';
import 'features/sharing_file/services/share_reciever.dart';
// Import the generated file
import 'firebase_options.dart';

final RouteObserver<PageRoute> routeObserver = RouteObserver<PageRoute>();
final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

Future<void> init() async {
  final sw = Stopwatch()..start();
  await HiveManager.init();
  AppLogger.log(message: 'Hive init : ${sw.elapsed}', action: LogAction.info);
  await ImageManager.init();
  AppLogger.log(
    message: 'image manager init: ${sw.elapsed}',
    action: LogAction.info,
  );
  await MigrationService.migrate();
  AppLogger.log(message: 'migration : ${sw.elapsed}', action: LogAction.info);
  Bloc.observer = CubitObserver();
  await dotenv.load();
  AppLogger.log(message: 'dotnet : ${sw.elapsed}', action: LogAction.info);

  initDI();
  AppLogger.log(message: 'initDi : ${sw.elapsed}', action: LogAction.info);
  final notificationService = sl<NotificationService>();
  await notificationService.requestPermission();
  await notificationService.init();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  await FirebaseAuthenticationService.init();
  AppLogger.log(
    message: 'notificationService : ${sw.elapsed}',
    action: LogAction.info,
  );
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final sw = Stopwatch()..start();
  AppLogger.log(
    message: '----- Before init : ${sw.elapsed}',
    action: LogAction.info,
  );
  await init();
  AppLogger.log(
    message: '----- After init : ${sw.elapsed}',
    action: LogAction.info,
  );
  sw.stop();
  tz.initializeTimeZones();

  runApp(
    MultiBlocProvider(
      providers: [
        BlocProvider(create: (context) => sl<LocaleCubit>()),
        BlocProvider(create: (context) => sl<ImportFileCubit>()),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  late String initialPage;
  @override
  void initState() {
    super.initState();
    ShareReceiver.start(context);
    // if (FirebaseAuthenticationService.checkCurrentUser != null) {
    //   AppLogger.log(message: "User is auth");
    //   initialPage = ScreensName.home;
    // } else {
    //   AppLogger.log(message: "User isn't auth");
    //   initialPage = ScreensName.welcome;
    // }
    // FirebaseAuthenticationService.checkAuthState().listen((user) {
    //   if (user != null) {
    //     AppLogger.log(message: "User become auth");
    //     navigatorKey.currentState?.pushReplacementNamed(ScreensName.home);
    //   } else {
    //     AppLogger.log(message: "User signed out");
    //     navigatorKey.currentState?.pushReplacementNamed(ScreensName.welcome);
    //   }
    // });
  }

  @override
  void dispose() {
    ShareReceiver.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<LocaleCubit, Locale>(
      builder: (context, locale) {
        return MaterialApp(
          theme: LightTheme(context: context).themeData,
          darkTheme: DarkTheme(context: context).themeData,
          locale: locale,
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          localeResolutionCallback: (deviceLocale, supportedLocales) {
            if (deviceLocale != null) {
              for (final locale in supportedLocales) {
                if (locale.languageCode == deviceLocale.languageCode) {
                  return locale;
                }
              }
            }
            return Locale(AppLanguage.ar.name);
          },
          themeMode: ThemeMode.light,
          navigatorKey: navigatorKey,
          debugShowCheckedModeBanner: false,
          onGenerateRoute: onGenerateRoute,
          navigatorObservers: [routeObserver],
          initialRoute: ScreensName.home,
          builder: (context, child) {
            return Directionality(
              textDirection: context.langCode == AppLanguage.ar
                  ? TextDirection.rtl
                  : TextDirection.ltr,
              child: BlocProvider(
                create: (context) => sl<UserCubit>(),
                child: child!,
              ),
            );
          },
        );
      },
    );
  }
}
