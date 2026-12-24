import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:weider/core/cubit_observer.dart';
import 'package:weider/core/dependency_injection/di.dart';
import 'package:weider/core/extension/locale_on_context.dart';
import 'package:weider/core/helpers/app_logger.dart';
import 'package:weider/core/theme/app_layout.dart';
import 'package:weider/core/routes.dart';
import 'package:weider/core/managers/image_manager.dart';
import 'package:weider/core/services/migration/migration_service.dart';
import 'package:weider/core/theme/app_theme.dart';
import 'package:weider/core/managers/hive_manager.dart';
import 'package:weider/core/utils/locale_cubit.dart';
import 'package:weider/core/utils/timezone_helper.dart';
import 'package:weider/features/notifications/data/data_sources/notification_log_local_data_source.dart';
import 'package:weider/features/notifications/presentation/controllers/notification_center_cubit.dart';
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

  configureLocalTimeZone();
  final notificationService = sl<NotificationService>();
  await notificationService.init();
  AppLogger.log(
    message: 'notificationService : ${sw.elapsed}',
    action: LogAction.info,
  );
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final view = WidgetsBinding.instance.platformDispatcher.views.firstOrNull;
  if (view != null && view.devicePixelRatio > 0 && !view.physicalSize.isEmpty) {
    final shortestSide = view.physicalSize.shortestSide / view.devicePixelRatio;
    if (shortestSide >= AppLayout.mediumBreakpoint) {
      await SystemChrome.setPreferredOrientations(DeviceOrientation.values);
    }
  }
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
        BlocProvider.value(value: sl<LocaleCubit>()),
        BlocProvider(create: (context) => sl<ImportFileCubit>()),
        BlocProvider(create: (context) => sl<UserCubit>()),
        BlocProvider(
          create: (context) =>
              sl<NotificationCenterCubit>()..loadNotifications(),
        ),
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

class _MyAppState extends State<MyApp> with WidgetsBindingObserver {
  late final ThemeData _lightTheme = LightTheme(context: context).themeData;
  late final ThemeData _darkTheme = DarkTheme(context: context).themeData;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    ShareReceiver.start(context);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      unawaited(sl<NotificationService>().requestPermission());
      unawaited(sl<NotificationLogLocalDataSource>().pruneOldLogs());
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      context.read<NotificationCenterCubit>().loadNotifications();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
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
            final mediaQuery = MediaQuery.of(context);
            final clampedTextScaler = mediaQuery.textScaler.clamp(
              minScaleFactor: 0.9,
              maxScaleFactor: 1.25,
            );
            return MediaQuery(
              data: mediaQuery.copyWith(textScaler: clampedTextScaler),
              child: Directionality(
                textDirection: context.langCode == AppLanguage.ar
                    ? TextDirection.rtl
                    : TextDirection.ltr,
                child: child!,
              ),
            );
          },
        );
      },
    );
  }
}
