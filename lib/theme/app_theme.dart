import 'package:flutter/material.dart';

/// High-contrast Dark Slate and Sunlight Light themes with 18sp farmer-readable body text.
class AppTheme {
  static const Color scaffoldBackground = Color(0xFF0B1120);
  static const Color surfaceCard = Color(0xFF1E293B);
  static const Color surfaceElevated = Color(0xFF273549);
  static const Color emeraldPrimary = Color(0xFF10B981);
  static const Color cyanAccent = Color(0xFF38BDF8);
  static const Color textPrimary = Color(0xFFF8FAFC);
  static const Color textSecondary = Color(0xFF94A3B8);
  static const Color borderSubtle = Color(0xFF334155);
  static const Color warningAmber = Color(0xFFF59E0B);
  static const Color dangerRed = Color(0xFFEF4444);

  // High-contrast Sunlight Light Mode colors for bright outdoor field readability.
  static const Color sunlightScaffold = Color(0xFFF1F5F9);
  static const Color sunlightSurface = Color(0xFFFFFFFF);
  static const Color sunlightPrimary = Color(0xFF047857);
  static const Color sunlightAccent = Color(0xFF0369A1);
  static const Color sunlightTextPrimary = Color(0xFF0F172A);
  static const Color sunlightTextSecondary = Color(0xFF334155);
  static const Color sunlightBorder = Color(0xFFCBD5E1);

  static Color diseaseColor(
    String className, {
    bool isUncertain = false,
    Brightness brightness = Brightness.dark,
  }) {
    if (isUncertain) {
      return brightness == Brightness.light
          ? const Color(0xFFB45309)
          : warningAmber;
    }
    final isLight = brightness == Brightness.light;
    switch (className.toLowerCase()) {
      case 'healthy':
        return isLight ? sunlightPrimary : emeraldPrimary;
      case 'redrot':
        return isLight ? const Color(0xFFB91C1C) : dangerRed;
      case 'rust':
        return isLight ? const Color(0xFFC2410C) : const Color(0xFFF97316);
      case 'mosaic':
        return isLight ? const Color(0xFF7E22CE) : const Color(0xFFA855F7);
      case 'yellow':
        return isLight ? const Color(0xFFA16207) : const Color(0xFFEAB308);
      default:
        return isLight ? sunlightAccent : cyanAccent;
    }
  }

  static IconData diseaseIcon(String className) {
    switch (className.toLowerCase()) {
      case 'healthy':
        return Icons.verified_rounded;
      case 'redrot':
        return Icons.dangerous_rounded;
      case 'rust':
        return Icons.grain_rounded;
      case 'mosaic':
        return Icons.blur_on_rounded;
      case 'yellow':
        return Icons.eco_rounded;
      default:
        return Icons.biotech_rounded;
    }
  }

  static TextTheme _readableTextTheme(Color primary, Color secondary) {
    return TextTheme(
      bodyLarge: TextStyle(
        color: primary,
        fontSize: 18,
        height: 1.48,
      ),
      bodyMedium: TextStyle(
        color: primary,
        fontSize: 16,
        height: 1.45,
      ),
      bodySmall: TextStyle(
        color: secondary,
        fontSize: 13.5,
        height: 1.4,
      ),
      titleLarge: TextStyle(
        color: primary,
        fontSize: 20,
        fontWeight: FontWeight.w700,
      ),
      titleMedium: TextStyle(
        color: primary,
        fontSize: 17.5,
        fontWeight: FontWeight.w700,
      ),
    );
  }

  static ThemeData get darkTheme {
    const colorScheme = ColorScheme.dark(
      primary: emeraldPrimary,
      onPrimary: Color(0xFF042F2E),
      secondary: cyanAccent,
      onSecondary: Color(0xFF082F49),
      surface: surfaceCard,
      onSurface: textPrimary,
      error: dangerRed,
      onError: Colors.white,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: scaffoldBackground,
      textTheme: _readableTextTheme(textPrimary, textSecondary),
      cardTheme: CardThemeData(
        color: surfaceCard,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: borderSubtle, width: 1),
        ),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: scaffoldBackground,
        foregroundColor: textPrimary,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          color: textPrimary,
          fontSize: 20,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.2,
        ),
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: Color(0xFF0F172A),
        selectedItemColor: emeraldPrimary,
        unselectedItemColor: textSecondary,
        type: BottomNavigationBarType.fixed,
        elevation: 8,
      ),
      chipTheme: ChipThemeData(
        backgroundColor: surfaceCard,
        selectedColor: emeraldPrimary.withValues(alpha: 0.2),
        side: const BorderSide(color: borderSubtle),
        labelStyle: const TextStyle(color: textPrimary, fontSize: 13.5),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surfaceCard,
        hintStyle: const TextStyle(color: textSecondary),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: borderSubtle),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: borderSubtle),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: emeraldPrimary, width: 1.5),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: emeraldPrimary,
          foregroundColor: const Color(0xFF042F2E),
          textStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: cyanAccent,
          side: const BorderSide(color: borderSubtle),
          textStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      ),
      dividerColor: borderSubtle,
      hintColor: textSecondary,
    );
  }

  static ThemeData get lightTheme {
    const colorScheme = ColorScheme.light(
      primary: sunlightPrimary,
      onPrimary: Colors.white,
      secondary: sunlightAccent,
      onSecondary: Colors.white,
      surface: sunlightSurface,
      onSurface: sunlightTextPrimary,
      error: Color(0xFFB91C1C),
      onError: Colors.white,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: sunlightScaffold,
      textTheme: _readableTextTheme(sunlightTextPrimary, sunlightTextSecondary),
      cardTheme: CardThemeData(
        color: sunlightSurface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: sunlightBorder, width: 1.3),
        ),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: sunlightSurface,
        foregroundColor: sunlightTextPrimary,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          color: sunlightTextPrimary,
          fontSize: 20,
          fontWeight: FontWeight.w800,
          letterSpacing: -0.2,
        ),
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: sunlightSurface,
        selectedItemColor: sunlightPrimary,
        unselectedItemColor: sunlightTextSecondary,
        type: BottomNavigationBarType.fixed,
        elevation: 8,
      ),
      chipTheme: ChipThemeData(
        backgroundColor: sunlightSurface,
        selectedColor: sunlightPrimary.withValues(alpha: 0.16),
        side: const BorderSide(color: sunlightBorder, width: 1.2),
        labelStyle: const TextStyle(
          color: sunlightTextPrimary,
          fontSize: 13.5,
          fontWeight: FontWeight.w600,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: sunlightSurface,
        hintStyle: const TextStyle(color: sunlightTextSecondary),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: sunlightBorder, width: 1.3),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: sunlightBorder, width: 1.3),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: sunlightPrimary, width: 2),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: sunlightPrimary,
          foregroundColor: Colors.white,
          textStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: sunlightAccent,
          side: const BorderSide(color: sunlightBorder, width: 1.4),
          textStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      ),
      dividerColor: sunlightBorder,
      hintColor: sunlightTextSecondary,
    );
  }
}
