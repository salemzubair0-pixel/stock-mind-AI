import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  AppTheme._();

  // =========================
  // Brand Colors (Matching exact StockMind AI screenshots)
  // =========================

  static const Color primary = Color(0xFF064E3B); // Deep Dark Teal
  static const Color primaryDark = Color(0xFF044738);
  static const Color primaryLight = Color(0xFF0D9488);
  static const Color accent = Color(0xFF10B981); // Bright Green
  static const Color accentGreen = Color(0xFF10B981);

  static const Color darkNavy = Color(0xFF0A2E28);

  // =========================
  // Background & Surfaces
  // =========================

  static const Color background = Color(0xFFF8FAFC);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color cardBg = Color(0xFFFFFFFF);
  static const Color softTeal = Color(0xFFE6F4EA);
  static const Color softBlue = Color(0xFFEFF6FF);
  static const Color softRed = Color(0xFFFEE2E2);

  // =========================
  // Text Colors
  // =========================

  static const Color textPrimary = Color(0xFF111827);
  static const Color textSecondary = Color(0xFF64748B);

  // =========================
  // Borders
  // =========================

  static const Color border = Color(0xFFE2E8F0);

  // =========================
  // Status Colors
  // =========================

  static const Color success = Color(0xFF16A34A);
  static const Color error = Color(0xFFDC2626);
  static const Color warning = Color(0xFFD97706);

  // Soft Badges Backgrounds
  static const Color successBg = Color(0xFFECFDF5);
  static const Color errorBg = Color(0xFFFEF2F2);
  static const Color warningBg = Color(0xFFFFFBEB);
  static const Color infoBg = Color(0xFFF0FDF4);
  static const Color primaryBg = Color(0xFFCCFBF1);

  // =========================
  // Light Theme
  // =========================

  static ThemeData get lightTheme {
    final baseTextTheme = TextTheme(
      displayLarge: const TextStyle(
        color: textPrimary,
        fontWeight: FontWeight.bold,
      ),
      displayMedium: const TextStyle(
        color: textPrimary,
        fontWeight: FontWeight.bold,
      ),
      headlineLarge: const TextStyle(
        color: textPrimary,
        fontWeight: FontWeight.bold,
      ),
      headlineMedium: const TextStyle(
        color: textPrimary,
        fontWeight: FontWeight.bold,
      ),
      titleLarge: const TextStyle(
        color: textPrimary,
        fontWeight: FontWeight.w700,
      ),
      titleMedium: const TextStyle(
        color: textPrimary,
        fontWeight: FontWeight.w600,
      ),
      bodyLarge: const TextStyle(
        color: textPrimary,
      ),
      bodyMedium: const TextStyle(
        color: textSecondary,
      ),
      bodySmall: const TextStyle(
        color: textSecondary,
      ),
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      scaffoldBackgroundColor: background,
      colorScheme: const ColorScheme.light(
        primary: primary,
        onPrimary: Colors.white,
        primaryContainer: Color(0xFFCCFBF1),
        onPrimaryContainer: primaryDark,
        secondary: accent,
        onSecondary: Colors.white,
        surface: surface,
        onSurface: textPrimary,
        error: error,
        onError: Colors.white,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: surface,
        foregroundColor: textPrimary,
        elevation: 0,
        centerTitle: false,
      ),
      cardTheme: const CardThemeData(
        color: surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.all(
            Radius.circular(16),
          ),
          side: BorderSide(
            color: border,
            width: 1,
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surface,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(
            color: border,
          ),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(
            color: border,
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(
            color: primary,
            width: 2,
          ),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(
            color: error,
          ),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(
            color: error,
            width: 2,
          ),
        ),
        hintStyle: const TextStyle(
          color: textSecondary,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primary,
          foregroundColor: Colors.white,
          elevation: 0,
          padding: const EdgeInsets.symmetric(
            horizontal: 24,
            vertical: 14,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: primary,
          side: const BorderSide(
            color: primary,
          ),
          padding: const EdgeInsets.symmetric(
            horizontal: 24,
            vertical: 14,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      textTheme: GoogleFonts.cairoTextTheme(baseTextTheme),
      dividerTheme: const DividerThemeData(
        color: border,
        thickness: 1,
      ),
    );
  }
}
