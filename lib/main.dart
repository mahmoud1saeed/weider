import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:weider/core/cubit_observer.dart';
import 'package:weider/core/dependency_injection/di.dart';
import 'package:weider/core/extension/locale_on_context.dart';
import 'package:weider/core/helpers/app_logger.dart';
import 'package:weider/core/routes.dart';
import 'package:weider/core/managers/image_manager.dart';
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

final RouteObserver<PageRoute> routeObserver = RouteObserver<PageRoute>();
final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

Future<void> init() async {
  final sw = Stopwatch()..start();
  await Future.wait([HiveManager.init(), ImageManager.init()]);
  AppLogger.log(
    message: 'Hive & ImageManager init : ${sw.elapsed}',
    action: LogAction.info,
  );
  await MigrationService.migrate();
  AppLogger.log(message: 'migration : ${sw.elapsed}', action: LogAction.info);
  Bloc.observer = CubitObserver();

  initDI();
  AppLogger.log(message: 'initDi : ${sw.elapsed}', action: LogAction.info);

  tz.initializeTimeZones();
  final notificationService = sl<NotificationService>();
  await notificationService.init();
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

  runApp(
    MultiBlocProvider(
      providers: [
        BlocProvider(create: (context) => sl<LocaleCubit>()),
        BlocProvider(create: (context) => sl<ImportFileCubit>()),
        BlocProvider(create: (context) => sl<UserCubit>()),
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
  late final ThemeData _lightTheme = LightTheme(context: context).themeData;
  late final ThemeData _darkTheme = DarkTheme(context: context).themeData;

  @override
  void initState() {
    super.initState();
    ShareReceiver.start(context);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      unawaited(sl<NotificationService>().requestPermission());
    });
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
          theme: _lightTheme,
          darkTheme: _darkTheme,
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
              child: child!,
            );
          },
        );
      },
    );
  }
}
