import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:weider/core/cubit_observer.dart';
import 'package:weider/core/dependency_injection/di.dart';
import 'package:weider/core/routes.dart';
import 'package:weider/core/theme/app_theme.dart';
import 'package:weider/core/utils/hive_prepared.dart';
import 'package:weider/core/utils/locale_cubit.dart';
import 'package:weider/features/user/domain/services/notification_service.dart';
import 'package:weider/features/user/presentation/controllers/user_cubit/user_cubit.dart';
import 'package:weider/l10n/app_localizations.dart';

final RouteObserver<PageRoute> routeObserver = RouteObserver<PageRoute>();
final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await HivePrepared.init();
  Bloc.observer = CubitObserver();
  await dotenv.load();

  tz.initializeTimeZones();

  initDI();
  final notificationService = sl<NotificationService>();
  await notificationService.requestPermission();
  await notificationService.init();
  runApp(
    // DevicePreview(
    //   enabled: !kReleaseMode,
    //   builder: (context) => MyApp(), // Wrap your app
    // ),
    const MyApp(),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<LocaleCubit, Locale>(
      bloc: sl<LocaleCubit>(),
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
            return const Locale('ar');
          },
          themeMode: ThemeMode.light,
          navigatorKey: navigatorKey,
          debugShowCheckedModeBanner: false,
          onGenerateRoute: onGenerateRoute,
          navigatorObservers: [routeObserver],
          initialRoute: ScreensName.home,
          builder: (context, child) {
            final locale = Localizations.localeOf(context);
            return Directionality(
              textDirection: locale.languageCode == 'ar'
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
