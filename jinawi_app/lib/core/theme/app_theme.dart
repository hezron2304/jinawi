import 'package:flutter/material.dart';

class AppColors {
  static const background = Color(0xFFF6FAF7);
  static const surface = Color(0xFFFFFFFF);
  static const surfaceSoft = Color(0xFFEEF6F1);
  static const primary = Color(0xFF2F7D5B);
  static const primaryDark = Color(0xFF1F5C42);
  static const primarySoft = Color(0xFFDCEFE6);
  static const limeSoft = Color(0xFFE6F4D7);
  static const accent = Color(0xFFE8B86D);
  static const accentBright = Color(0xFFF2C94C);
  static const text = Color(0xFF1F2D27);
  static const textMuted = Color(0xFF6B7C75);
  static const border = Color(0xFFE3ECE7);
  static const danger = Color(0xFFD96C5A);
  static const dangerSoft = Color(0xFFFBEAE8);
  static const warning = Color(0xFFE7A23C);
  static const warningSoft = Color(0xFFFDF3E2);
  static const success = Color(0xFF3A9D6B);
  static const successSoft = Color(0xFFE8F5EE);
}

class AppTheme {
  static ThemeData get light {
    final base = ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: AppColors.background,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.primary,
        primary: AppColors.primary,
        surface: AppColors.surface,
        onSurface: AppColors.text,
        brightness: Brightness.light,
      ),
    );
    return base.copyWith(
      textTheme: base.textTheme.apply(
        bodyColor: AppColors.text,
        displayColor: AppColors.text,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        foregroundColor: AppColors.text,
        centerTitle: false,
      ),
      cardTheme: CardThemeData(
        color: AppColors.surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: AppColors.border),
        ),
      ),
      dividerColor: AppColors.border,
    );
  }

  static ThemeData get dark {
    const darkBg = Color(0xFF111A16);
    const darkSurface = Color(0xFF192620);
    const darkBorder = Color(0xFF283C33);
    final base = ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: darkBg,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.primary,
        primary: const Color(0xFF4BAE82),
        surface: darkSurface,
        onSurface: const Color(0xFFEBF3EE),
        brightness: Brightness.dark,
      ),
    );
    return base.copyWith(
      cardTheme: CardThemeData(
        color: darkSurface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: darkBorder),
        ),
      ),
      dividerColor: darkBorder,
    );
  }
}
