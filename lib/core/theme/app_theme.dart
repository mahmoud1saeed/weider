import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:weider/core/extension/text_style_on_context.dart';
import 'package:weider/core/theme/app_colors.dart';

abstract class AppTheme {
  final BuildContext context;
  Brightness get brightness;
  // AppColors colors = AppColors();
  Color background = AppColors.surface;

  AppTheme({required this.context});

  ThemeData get themeData => ThemeData(
    primaryColor: AppColors.primary,
    scaffoldBackgroundColor: AppColors.surface,

    // fontFamily: 'Cairo',
    pageTransitionsTheme: const PageTransitionsTheme(
      builders: {
        TargetPlatform.android: CupertinoPageTransitionsBuilder(),
        TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
      },
    ),
    appBarTheme: AppBarTheme(
      centerTitle: true,
      titleTextStyle: context.semiB18,
      backgroundColor: AppColors.surface,
      foregroundColor: AppColors.white,
    ),
    brightness: brightness,
    useMaterial3: true,
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppColors.surface,

      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        // borderSide: BorderSide.none,
      ),
      errorBorder: OutlineInputBorder(
        borderSide: BorderSide(color: AppColors.expireColor),
      ),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ButtonStyle(
        backgroundColor: WidgetStatePropertyAll(AppColors.primary),
        shadowColor: WidgetStatePropertyAll(AppColors.surface),
        foregroundColor: WidgetStatePropertyAll(AppColors.white),
      ),
    ),

    // iconTheme: IconThemeData(color: AppColors.onSecondary),
    // floatingActionButtonTheme: FloatingActionButtonThemeData(
    //   backgroundColor: AppColors.primary,
    //   foregroundColor: AppColors.onSecondary,
    // ),
  );
}

class LightTheme extends AppTheme {
  LightTheme({required super.context});

  // @override
  // Color get background => AppColors.backgroundLight;

  @override
  Brightness get brightness => Brightness.light;
}

class DarkTheme extends AppTheme {
  DarkTheme({required super.context});

  // @override
  // Color get background => AppColors.backgroundDark;

  @override
  Brightness get brightness => Brightness.dark;
}
