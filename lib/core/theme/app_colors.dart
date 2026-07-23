import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // --- Primary Colors ---
  static const Color primary = Color(0xFFCAF300); // 100%
  static const Color primaryDark = Color(0xFF171E00); // 100%
  static const Color primaryLighter = Color(0xFFC5C9AC); // 100%

  // Primary with Opacity
  static const Color primaryOpacity20 = Color(0x33CAF300); // 20%
  static const Color primaryOpacity10 = Color(0x1ACAF300); // 10%

  // --- Neutral & Surface Colors ---
  static const Color white = Color(0xFFFFFFFF); // 100%
  static const Color whiteOpacity02 = Color(0x01FFFFFF); // 0.2%

  static const Color surfaceLowest = Color(0xFF0E0E0E); // 100%
  static const Color surface = Color(0xFF131313); // 100%
  static const Color surfaceLow = Color(0xFF1C1B1B); // 100%
  static const Color surfaceVariant = Color(0xFF201F1F); // 100%
  static const Color surfaceBright = Color(0xFF2A2A2A); // 100%
  static const Color neutralBorder = Color(0xFF353534); // 100%
  static const Color lightGray = Color(0xFFE5E2E1); // 100%
  static const Color gray = Color(0xFF6B7280); // 100%

  // Neutrals with Opacity
  static const Color surfaceOpacity80 = Color(0xCC131313); // 80%
  static const Color surfaceDarkOpacity80 = Color(0xCC1E1E1E); // 80%
  static const Color surfaceBrightOpacity50 = Color(0x802A2A2A); // 50%

  // --- Olive / Accent Colors ---
  static const Color olive = Color(0xFF444932); // 100%
  static const Color oliveOpacity50 = Color(0x80444932); // 50%
  static const Color oliveOpacity30 = Color(0x4D444932); // 30%

  // --- Functional & Status Colors ---
  static const Color statusBlue = Color(0xFF3B82F6); // 100%
  static const Color statusOrange = Color(0xFFF97316); // 100%

  static const Color errorLight = Color(0xFFFFB4AB); // 100%
  static const Color expireColor = Color(0xFF690005); // 100%
  static const Color errorDark = Color(0xFF93000A); // 100%
}
