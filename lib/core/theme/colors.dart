import 'package:flutter/material.dart';

/// Design Tokens for NutriLens Color System.
/// Primary Accent: Emerald Mint (#12D18E) - Dark Mode First.
class AppColors {
  AppColors._();

  // Primary Accent & Variants
  static const Color primary = Color(0xFF12D18E);
  static const Color primaryDark = Color(0xFF0EA271);
  static const Color primarySoft = Color(0x1A12D18E); // 10% opacity

  // Dark Theme Tokens (Default)
  static const Color darkBackground = Color(0xFF0B0F14);
  static const Color darkSurface = Color(0xFF141A21);
  static const Color darkSurfaceAlt = Color(0xFF1C242D);
  static const Color darkBorder = Color(0xFF26303A);
  static const Color darkTextPrimary = Color(0xFFF5F7FA);
  static const Color darkTextSecondary = Color(0xFF9AA7B4);

  // Light Theme Tokens
  static const Color lightBackground = Color(0xFFF7F9FB);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightSurfaceAlt = Color(0xFFEDF1F5);
  static const Color lightBorder = Color(0xFFDDE3EA);
  static const Color lightTextPrimary = Color(0xFF0B0F14);
  static const Color lightTextSecondary = Color(0xFF637381);

  // Status & Feedback
  static const Color error = Color(0xFFFF5A5F);
  static const Color warning = Color(0xFFFFB020);
  static const Color success = Color(0xFF12D18E);

  // Nutrition Macro Tokens
  static const Color carbs = Color(0xFFFFB020);   // Amber
  static const Color protein = Color(0xFF12D18E); // Emerald Mint
  static const Color fat = Color(0xFF5B8DEF);     // Soft Blue
  static const Color calories = Color(0xFFFF7043); // Warm Coral
}
