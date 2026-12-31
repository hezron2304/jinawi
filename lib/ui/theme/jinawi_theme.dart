import 'package:flutter/material.dart';

class JinawiColors {
  JinawiColors._();

  // Light Botanical Palette
  static const Color emeraldPrimary = Color(0xFF136B3B);
  static const Color emeraldDark = Color(0xFF0B4F2B);
  static const Color emeraldSoft = Color(0xFF1E844A);
  static const Color mintContainer = Color(0xFFE1F2DA);
  static const Color leafSecondary = Color(0xFF76B83F);
  static const Color limePastel = Color(0xFFEAF6D6);
  static const Color sageSurface = Color(0xFFF0F6E6);
  static const Color creamBackground = Color(0xFFF7F8F1);
  static const Color pureCard = Color(0xFFFFFFFF);
  static const Color cardStrokeLight = Color(0xFFE7ECDE);
  static const Color outlineVariantLight = Color(0xFFEFF3E8);

  static const Color goldTertiary = Color(0xFFF3B731);
  static const Color goldContainer = Color(0xFFFFF4D1);
  static const Color coralError = Color(0xFFE54842);
  static const Color coralContainer = Color(0xFFFCE6E4);

  static const Color inkPrimary = Color(0xFF162C22);
  static const Color inkSecondary = Color(0xFF5A6B62);
  static const Color inkMuted = Color(0xFF84948B);

  // Dark Botanical Palette
  static const Color darkBackground = Color(0xFF0D1913);
  static const Color darkSurface = Color(0xFF15251D);
  static const Color darkSurfaceVariant = Color(0xFF1D3227);
  static const Color darkStroke = Color(0xFF284235);
  static const Color darkOutlineVariant = Color(0xFF20362B);
  static const Color darkPrimary = Color(0xFF4CC37A);
  static const Color darkPrimaryContainer = Color(0xFF17462B);
  static const Color darkSecondary = Color(0xFF93D45F);
  static const Color darkTertiary = Color(0xFFF6C655);
  static const Color darkError = Color(0xFFF46B65);
  static const Color darkErrorContainer = Color(0xFF4A1F1D);
  static const Color darkInkPrimary = Color(0xFFEAF3EC);
  static const Color darkInkSecondary = Color(0xFFA0B6A8);
}

class JinawiTheme {
  JinawiTheme._();

  static const String headingFont = 'PlusJakartaSans';
  static const String bodyFont = 'Inter';

  static TextTheme _buildTextTheme(Color onSurface, Color onSurfaceVariant) {
    return TextTheme(
      displaySmall: TextStyle(
        fontFamily: headingFont,
        fontWeight: FontWeight.w800,
        fontSize: 30,
        height: 1.2,
        letterSpacing: -0.5,
        color: onSurface,
      ),
      headlineLarge: TextStyle(
        fontFamily: headingFont,
        fontWeight: FontWeight.w800,
        fontSize: 28,
        height: 1.2,
        letterSpacing: -0.4,
        color: onSurface,
      ),
      headlineMedium: TextStyle(
        fontFamily: headingFont,
        fontWeight: FontWeight.w700,
        fontSize: 24,
        height: 1.25,
        letterSpacing: -0.3,
        color: onSurface,
      ),
      headlineSmall: TextStyle(
        fontFamily: headingFont,
        fontWeight: FontWeight.w700,
        fontSize: 20,
        height: 1.3,
        letterSpacing: -0.2,
        color: onSurface,
      ),
      titleLarge: TextStyle(
        fontFamily: headingFont,
        fontWeight: FontWeight.w700,
        fontSize: 18,
        height: 1.33,
        color: onSurface,
      ),
      titleMedium: TextStyle(
        fontFamily: headingFont,
        fontWeight: FontWeight.w600,
        fontSize: 15,
        height: 1.33,
        color: onSurface,
      ),
      titleSmall: TextStyle(
        fontFamily: headingFont,
        fontWeight: FontWeight.w600,
        fontSize: 13,
        height: 1.38,
        color: onSurface,
      ),
      bodyLarge: TextStyle(
        fontFamily: bodyFont,
        fontWeight: FontWeight.w400,
        fontSize: 15,
        height: 1.46,
        color: onSurface,
      ),
      bodyMedium: TextStyle(
        fontFamily: bodyFont,
        fontWeight: FontWeight.w400,
        fontSize: 13,
        height: 1.46,
        color: onSurface,
      ),
      bodySmall: TextStyle(
        fontFamily: bodyFont,
        fontWeight: FontWeight.w400,
        fontSize: 11.5,
        height: 1.4,
        color: onSurfaceVariant,
      ),
      labelLarge: TextStyle(
        fontFamily: headingFont,
        fontWeight: FontWeight.w600,
        fontSize: 13,
        height: 1.38,
        color: onSurface,
      ),
      labelMedium: TextStyle(
        fontFamily: headingFont,
        fontWeight: FontWeight.w500,
        fontSize: 11.5,
        height: 1.39,
        color: onSurfaceVariant,
      ),
      labelSmall: TextStyle(
        fontFamily: bodyFont,
        fontWeight: FontWeight.w500,
        fontSize: 10,
        height: 1.4,
        color: onSurfaceVariant,
      ),
    );
  }

  static ThemeData light() {
    const scheme = ColorScheme(
      brightness: Brightness.light,
      primary: JinawiColors.emeraldPrimary,
      onPrimary: Colors.white,
      primaryContainer: JinawiColors.mintContainer,
      onPrimaryContainer: JinawiColors.emeraldDark,
      secondary: JinawiColors.leafSecondary,
      onSecondary: Colors.white,
      secondaryContainer: JinawiColors.limePastel,
      onSecondaryContainer: JinawiColors.inkPrimary,
      tertiary: JinawiColors.goldTertiary,
      onTertiary: JinawiColors.inkPrimary,
      tertiaryContainer: JinawiColors.goldContainer,
      onTertiaryContainer: Color(0xFF5A4000),
      error: JinawiColors.coralError,
      onError: Colors.white,
      errorContainer: JinawiColors.coralContainer,
      onErrorContainer: Color(0xFF8C1D18),
      surface: JinawiColors.pureCard,
      onSurface: JinawiColors.inkPrimary,
      surfaceContainerHighest: JinawiColors.sageSurface,
      onSurfaceVariant: JinawiColors.inkSecondary,
      outline: JinawiColors.cardStrokeLight,
      outlineVariant: JinawiColors.outlineVariantLight,
      shadow: Colors.black26,
      scrim: Colors.black54,
      inverseSurface: JinawiColors.darkSurface,
      onInverseSurface: JinawiColors.darkInkPrimary,
      inversePrimary: JinawiColors.darkPrimary,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: JinawiColors.creamBackground,
      fontFamily: bodyFont,
      textTheme: _buildTextTheme(scheme.onSurface, scheme.onSurfaceVariant),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          shape: const StadiumBorder(),
          backgroundColor: scheme.primary,
          foregroundColor: scheme.onPrimary,
          textStyle: const TextStyle(
            fontFamily: headingFont,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          shape: const StadiumBorder(),
          foregroundColor: scheme.primary,
          side: BorderSide(color: scheme.onSurfaceVariant.withValues(alpha: 0.28)),
          textStyle: const TextStyle(
            fontFamily: headingFont,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      cardTheme: CardThemeData(
        color: scheme.surface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: scheme.outline.withValues(alpha: 0.7)),
        ),
      ),
    );
  }

  static ThemeData dark() {
    const scheme = ColorScheme(
      brightness: Brightness.dark,
      primary: JinawiColors.darkPrimary,
      onPrimary: Color(0xFF062112),
      primaryContainer: JinawiColors.darkPrimaryContainer,
      onPrimaryContainer: Color(0xFFBDF2CF),
      secondary: JinawiColors.darkSecondary,
      onSecondary: Color(0xFF102405),
      secondaryContainer: Color(0xFF213C1B),
      onSecondaryContainer: JinawiColors.darkInkPrimary,
      tertiary: JinawiColors.darkTertiary,
      onTertiary: Color(0xFF332300),
      tertiaryContainer: Color(0xFF47360A),
      onTertiaryContainer: Color(0xFFFFE59E),
      error: JinawiColors.darkError,
      onError: Color(0xFF3B0907),
      errorContainer: JinawiColors.darkErrorContainer,
      onErrorContainer: Color(0xFFFFB4AB),
      surface: JinawiColors.darkSurface,
      onSurface: JinawiColors.darkInkPrimary,
      surfaceContainerHighest: JinawiColors.darkSurfaceVariant,
      onSurfaceVariant: JinawiColors.darkInkSecondary,
      outline: JinawiColors.darkStroke,
      outlineVariant: JinawiColors.darkOutlineVariant,
      shadow: Colors.black54,
      scrim: Colors.black87,
      inverseSurface: JinawiColors.pureCard,
      onInverseSurface: JinawiColors.inkPrimary,
      inversePrimary: JinawiColors.emeraldPrimary,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: JinawiColors.darkBackground,
      fontFamily: bodyFont,
      textTheme: _buildTextTheme(scheme.onSurface, scheme.onSurfaceVariant),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          shape: const StadiumBorder(),
          backgroundColor: scheme.primary,
          foregroundColor: scheme.onPrimary,
          textStyle: const TextStyle(
            fontFamily: headingFont,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          shape: const StadiumBorder(),
          foregroundColor: scheme.primary,
          side: BorderSide(color: scheme.onSurfaceVariant.withValues(alpha: 0.3)),
          textStyle: const TextStyle(
            fontFamily: headingFont,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      cardTheme: CardThemeData(
        color: scheme.surface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: scheme.outline.withValues(alpha: 0.7)),
        ),
      ),
    );
  }
}

