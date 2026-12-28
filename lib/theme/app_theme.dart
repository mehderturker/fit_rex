import 'package:flutter/material.dart';

class FitRexColors {
  static const Color bg = Color(0xFF090A0D);
  static const Color surface = Color(0xFF111317);
  static const Color card = Color(0xFF191C22);
  static const Color cardAlt = Color(0xFF21252D);
  static const Color border = Color(0xFF2A2F3A);
  static const Color text = Color(0xFFF3F4F6);
  static const Color muted = Color(0xFF9CA3AF);
  static const Color gold = Color(0xFFE6C25B);
  static const Color goldDark = Color(0xFFB9932F);
  static const Color green = Color(0xFF26A66B);
  static const Color red = Color(0xFFEF4444);
}

ThemeData buildFitRexTheme() {
  return ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    scaffoldBackgroundColor: FitRexColors.bg,
    colorScheme: const ColorScheme.dark(
      primary: FitRexColors.gold,
      onPrimary: Color(0xFF111317),
      secondary: FitRexColors.green,
      surface: FitRexColors.surface,
      onSurface: FitRexColors.text,
    ),
    cardTheme: CardThemeData(
      color: FitRexColors.card,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: FitRexColors.border),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: FitRexColors.surface,
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: FitRexColors.border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: FitRexColors.border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: FitRexColors.gold, width: 1.5),
      ),
      labelStyle: const TextStyle(color: FitRexColors.muted, fontSize: 13),
      hintStyle: const TextStyle(color: FitRexColors.muted, fontSize: 13),
    ),
  );
}
