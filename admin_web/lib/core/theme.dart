import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AdminTheme {
  static const Color bgBase = Color(0xFF0B0F14);
  static const Color surface1 = Color(0xFF141A21);
  static const Color surface2 = Color(0xFF1C242D);
  static const Color surface3 = Color(0xFF232D38);

  static const Color emerald = Color(0xFF12D18E);
  static const Color emeraldBright = Color(0xFF2AF0A6);
  static const Color emeraldTint = Color(0x1F12D18E);

  static const Color textPrimary = Color(0xFFF4F7FA);
  static const Color textSecondary = Color(0xFF9AA7B4);
  static const Color textTertiary = Color(0xFF5E6B78);
  static const Color textOnEmerald = Color(0xFF06251A);

  static const Color error = Color(0xFFFF4D4D);
  static const Color warning = Color(0xFFF5A623);
  static const Color info = Color(0xFF4A90E2);

  static ThemeData get themeData {
    return ThemeData.dark().copyWith(
      scaffoldBackgroundColor: bgBase,
      primaryColor: emerald,
      colorScheme: const ColorScheme.dark(
        primary: emerald,
        surface: surface1,
        error: error,
      ),
      cardTheme: const CardThemeData(
        color: surface1,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(16)),
          side: BorderSide(color: Color(0x1AFFFFFF)),
        ),
      ),
      dialogTheme: const DialogThemeData(
        backgroundColor: surface1,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(20))),
      ),
      textTheme: GoogleFonts.interTextTheme(ThemeData.dark().textTheme).copyWith(
        displayLarge: GoogleFonts.inter(color: textPrimary, fontSize: 32, fontWeight: FontWeight.bold),
        titleLarge: GoogleFonts.inter(color: textPrimary, fontSize: 20, fontWeight: FontWeight.bold),
        titleMedium: GoogleFonts.inter(color: textPrimary, fontSize: 16, fontWeight: FontWeight.w600),
        bodyLarge: GoogleFonts.inter(color: textPrimary, fontSize: 15),
        bodyMedium: GoogleFonts.inter(color: textSecondary, fontSize: 14),
        labelLarge: GoogleFonts.inter(color: textOnEmerald, fontSize: 14, fontWeight: FontWeight.w600),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surface2,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0x1AFFFFFF)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0x1AFFFFFF)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: emerald, width: 1.5),
        ),
        labelStyle: const TextStyle(color: textSecondary),
        hintStyle: const TextStyle(color: textTertiary),
      ),
    );
  }
}
