import 'package:flutter/material.dart';

/// Refined Design Tokens for NutriLens (§2)
/// Emerald Mint (#12D18E) Dark-Mode-First System
class AppColors {
  AppColors._();

  // Backgrounds (layered)
  static const Color bgBase = Color(0xFF0B0F14);
  static const Color surface1 = Color(0xFF141A21);
  static const Color surface2 = Color(0xFF1C242D);
  static const Color surface3 = Color(0xFF232D38);

  // Brand Accent
  static const Color emerald = Color(0xFF12D18E);
  static const Color emeraldBright = Color(0xFF2AF0A6);
  static const Color emeraldDim = Color(0xFF0E9E6C);
  static const Color emeraldTint = Color(0x1F12D18E); // 12% opacity rgba(18,209,142,0.12)

  // Legacy mappings for backwards compatibility
  static const Color primary = emerald;
  static const Color primaryDark = emeraldDim;
  static const Color primarySoft = emeraldTint;
  static const Color darkBackground = bgBase;
  static const Color darkSurface = surface1;
  static const Color darkSurfaceAlt = surface2;

  // Macro Semantic Colors (consistent across app)
  static const Color protein = Color(0xFF12D18E);  // Emerald Mint
  static const Color carbs = Color(0xFFF5A623);    // Amber
  static const Color fat = Color(0xFF4A90E2);      // Blue
  static const Color calories = Color(0xFFFF6B4A); // Coral / Orange

  // Text Colors
  static const Color textPrimary = Color(0xFFF4F7FA);
  static const Color textSecondary = Color(0xFF9AA7B4);
  static const Color textTertiary = Color(0xFF5E6B78);
  static const Color textOnEmerald = Color(0xFF06251A);

  // Legacy text mappings for backwards compatibility
  static const Color darkTextPrimary = textPrimary;
  static const Color darkTextSecondary = textSecondary;
  static const Color lightTextPrimary = textPrimary;
  static const Color lightTextSecondary = textSecondary;

  // Borders & Utility
  static const Color borderSubtle = Color(0x0F26303A); // ~6% opacity
  static const Color borderStrong = Color(0x1F9AA7B4); // ~12% opacity
  static const Color darkBorder = borderStrong;
  static const Color lightBorder = borderStrong;
  static const Color lightBackground = bgBase;
  static const Color lightSurface = surface1;
  static const Color lightSurfaceAlt = surface2;

  static const Color error = Color(0xFFFF5A5F);
  static const Color warning = Color(0xFFF5A623);
  static const Color success = Color(0xFF12D18E);

  // Elevation / Shadows
  static const List<BoxShadow> shadowSm = [
    BoxShadow(color: Color(0x40000000), blurRadius: 8, offset: Offset(0, 2)),
  ];

  static const List<BoxShadow> shadowMd = [
    BoxShadow(color: Color(0x59000000), blurRadius: 20, offset: Offset(0, 6)),
  ];

  static const List<BoxShadow> shadowGlow = [
    BoxShadow(color: Color(0x5912D18E), blurRadius: 24, offset: Offset(0, 0)),
  ];
}
