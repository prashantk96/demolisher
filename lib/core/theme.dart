import 'package:flutter/material.dart';

/// Industrial metallic + safety orange design tokens for Demolition Empire.
class EmpireColors {
  EmpireColors._();

  static const Color bgDark = Color(0xFF0E1116);
  static const Color surface = Color(0xFF171C24);
  static const Color surfaceElevated = Color(0xFF202733);
  static const Color border = Color(0xFF2E3847);

  static const Color accent = Color(0xFFF59E0B);
  static const Color accentBright = Color(0xFFFFB020);
  static const Color danger = Color(0xFFEF4444);
  static const Color success = Color(0xFF22C55E);
  static const Color info = Color(0xFF38BDF8);

  static const Color textPrimary = Color(0xFFF1F5F9);
  static const Color textSecondary = Color(0xFF94A3B8);
  static const Color textMuted = Color(0xFF64748B);
}

ThemeData buildEmpireTheme() {
  return ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    scaffoldBackgroundColor: EmpireColors.bgDark,
    colorScheme: const ColorScheme.dark(
      primary: EmpireColors.accent,
      secondary: EmpireColors.accentBright,
      surface: EmpireColors.surface,
      error: EmpireColors.danger,
      onPrimary: Color(0xFF0F172A),
      onSurface: EmpireColors.textPrimary,
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: EmpireColors.surface,
      foregroundColor: EmpireColors.textPrimary,
      elevation: 0,
      centerTitle: false,
    ),
    cardTheme: CardThemeData(
      color: EmpireColors.surface,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: const BorderSide(color: EmpireColors.border),
      ),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: EmpireColors.accent,
        foregroundColor: const Color(0xFF0F172A),
        textStyle: const TextStyle(fontWeight: FontWeight.w800, letterSpacing: 0.4),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: EmpireColors.textPrimary,
        side: const BorderSide(color: EmpireColors.border),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    ),
  );
}
