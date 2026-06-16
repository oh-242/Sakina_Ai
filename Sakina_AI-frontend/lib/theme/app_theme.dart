import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  // ---------------- DARK MODE ---------------- //
  static const Color background = Color(0xFF0F172A);
  static const Color surfaceColor = Color(0x331E293B);

  static const Color cyanPulse = Color(0xFF2DD4BF);
  static const Color tealGlow = Color(0xFF14B8A6);
  static const Color amberDeadline = Color(0xFFF59E0B);
  static const Color warningRed = Color(0xFFEF4444);

  static const Color textPrimary = Color(0xFFF8FAFC);
  static const Color textSecondary = Color(0xFF94A3B8);

  static ThemeData darkTheme(Locale locale) {
    final isArabic = locale.languageCode == 'ar';
    final baseTextTheme = isArabic
        ? GoogleFonts.cairoTextTheme(ThemeData.dark().textTheme)
        : GoogleFonts.interTextTheme(ThemeData.dark().textTheme);

    return ThemeData(
      brightness: Brightness.dark,
      scaffoldBackgroundColor: background,
      useMaterial3: true,
      textTheme: baseTextTheme.copyWith(
        displayLarge: isArabic
            ? GoogleFonts.cairo(color: textPrimary, fontWeight: FontWeight.bold)
            : GoogleFonts.outfit(color: textPrimary, fontWeight: FontWeight.bold),
        displayMedium: isArabic
            ? GoogleFonts.cairo(color: textPrimary, fontWeight: FontWeight.bold)
            : GoogleFonts.outfit(color: textPrimary, fontWeight: FontWeight.bold),
        titleLarge: isArabic
            ? GoogleFonts.cairo(color: textPrimary, fontWeight: FontWeight.w600, letterSpacing: 1.2)
            : GoogleFonts.outfit(color: textPrimary, fontWeight: FontWeight.w600, letterSpacing: 1.2),
        bodyLarge: isArabic
            ? GoogleFonts.cairo(color: textPrimary)
            : GoogleFonts.inter(color: textPrimary),
        bodyMedium: isArabic
            ? GoogleFonts.cairo(color: textSecondary)
            : GoogleFonts.inter(color: textSecondary),
      ),
      colorScheme: const ColorScheme.dark(
        primary: cyanPulse,
        secondary: tealGlow,
        surface: background,
        error: warningRed,
      ),
    );
  }

  // ---------------- LIGHT MODE ---------------- //
  static const Color lightBackground = Color(0xFFF8FAFC);
  static const Color lightSurfaceColor = Color(0xFFFFFFFF);

  static const Color emeraldPulse = Color(0xFF10B981);
  static const Color navyGlow = Color(0xFF1E3A8A);
  static const Color lightAmber = Color(0xFFF59E0B);
  static const Color lightRed = Color(0xFFEF4444);

  static const Color textPrimaryLight = Color(0xFF1E293B);
  static const Color textSecondaryLight = Color(0xFF64748B);

  static ThemeData lightTheme(Locale locale) {
    final isArabic = locale.languageCode == 'ar';
    final baseTextTheme = isArabic
        ? GoogleFonts.cairoTextTheme(ThemeData.light().textTheme)
        : GoogleFonts.interTextTheme(ThemeData.light().textTheme);

    return ThemeData(
      brightness: Brightness.light,
      scaffoldBackgroundColor: lightBackground,
      useMaterial3: true,
      textTheme: baseTextTheme.copyWith(
        displayLarge: isArabic
            ? GoogleFonts.cairo(color: textPrimaryLight, fontWeight: FontWeight.bold)
            : GoogleFonts.outfit(color: textPrimaryLight, fontWeight: FontWeight.bold),
        displayMedium: isArabic
            ? GoogleFonts.cairo(color: textPrimaryLight, fontWeight: FontWeight.bold)
            : GoogleFonts.outfit(color: textPrimaryLight, fontWeight: FontWeight.bold),
        titleLarge: isArabic
            ? GoogleFonts.cairo(color: textPrimaryLight, fontWeight: FontWeight.w600, letterSpacing: 1.2)
            : GoogleFonts.outfit(color: textPrimaryLight, fontWeight: FontWeight.w600, letterSpacing: 1.2),
        bodyLarge: isArabic
            ? GoogleFonts.cairo(color: textPrimaryLight)
            : GoogleFonts.inter(color: textPrimaryLight),
        bodyMedium: isArabic
            ? GoogleFonts.cairo(color: textSecondaryLight)
            : GoogleFonts.inter(color: textSecondaryLight),
      ),
      colorScheme: const ColorScheme.light(
        primary: emeraldPulse,
        secondary: navyGlow,
        surface: lightSurfaceColor,
        error: lightRed,
      ),
    );
  }
}
