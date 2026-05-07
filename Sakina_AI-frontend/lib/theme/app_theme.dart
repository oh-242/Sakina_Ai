import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  // ---------------- DARK MODE ---------------- //
  // Deep space base colors
  static const Color background = Color(0xFF0F172A);
  static const Color surfaceColor = Color(0x331E293B); 
  
  // Neon accents
  static const Color cyanPulse = Color(0xFF2DD4BF);
  static const Color tealGlow = Color(0xFF14B8A6);
  static const Color amberDeadline = Color(0xFFF59E0B);
  static const Color warningRed = Color(0xFFEF4444);
  
  // Text Colors
  static const Color textPrimary = Color(0xFFF8FAFC);
  static const Color textSecondary = Color(0xFF94A3B8);

  static ThemeData get darkTheme {
    return ThemeData(
      brightness: Brightness.dark,
      scaffoldBackgroundColor: background,
      useMaterial3: true,
      textTheme: GoogleFonts.interTextTheme(ThemeData.dark().textTheme).copyWith(
        displayLarge: GoogleFonts.outfit(color: textPrimary, fontWeight: FontWeight.bold),
        displayMedium: GoogleFonts.outfit(color: textPrimary, fontWeight: FontWeight.bold),
        titleLarge: GoogleFonts.outfit(color: textPrimary, fontWeight: FontWeight.w600, letterSpacing: 1.2),
        bodyLarge: GoogleFonts.inter(color: textPrimary),
        bodyMedium: GoogleFonts.inter(color: textSecondary),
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
  // Clean, crisp base colors
  static const Color lightBackground = Color(0xFFF8FAFC); // Very light slate grey
  static const Color lightSurfaceColor = Color(0xFFFFFFFF); // Pure white
  
  // Accents
  static const Color emeraldPulse = Color(0xFF10B981);
  static const Color navyGlow = Color(0xFF1E3A8A);
  static const Color lightAmber = Color(0xFFF59E0B); // Amber is fine for both
  static const Color lightRed = Color(0xFFEF4444);
  
  // Text Colors
  static const Color textPrimaryLight = Color(0xFF1E293B);
  static const Color textSecondaryLight = Color(0xFF64748B);

  static ThemeData get lightTheme {
    return ThemeData(
      brightness: Brightness.light,
      scaffoldBackgroundColor: lightBackground,
      useMaterial3: true,
      textTheme: GoogleFonts.interTextTheme(ThemeData.light().textTheme).copyWith(
        displayLarge: GoogleFonts.outfit(color: textPrimaryLight, fontWeight: FontWeight.bold),
        displayMedium: GoogleFonts.outfit(color: textPrimaryLight, fontWeight: FontWeight.bold),
        titleLarge: GoogleFonts.outfit(color: textPrimaryLight, fontWeight: FontWeight.w600, letterSpacing: 1.2),
        bodyLarge: GoogleFonts.inter(color: textPrimaryLight),
        bodyMedium: GoogleFonts.inter(color: textSecondaryLight),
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
