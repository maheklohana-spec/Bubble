import 'package:flutter/material.dart';

abstract final class BubbleTheme {
  static const blush = Color(0xFFFCEAF0);
  static const plum = Color(0xFF5E103B);
  static const rose = Color(0xFFE2597A);

  static const paper = Color(0xFFFFF8FA);
  static const line = Color(0xFFEED8E1);
  static const muted = Color(0xFF70455D);

  static final light = ThemeData(
    colorScheme: ColorScheme.fromSeed(
      seedColor: plum,
      surface: Colors.white,
      primary: plum,
      secondary: rose,
    ),
    scaffoldBackgroundColor: paper,
    appBarTheme: const AppBarTheme(
      backgroundColor: paper,
      foregroundColor: plum,
      elevation: 0,
      scrolledUnderElevation: 0,
      titleTextStyle: TextStyle(
        color: plum, fontSize: 21, fontWeight: FontWeight.w700,
      ),
    ),
    cardTheme: CardThemeData(
      color: Colors.white,
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: const BorderSide(color: line),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: line),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: plum, width: 1.5),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: plum,
        minimumSize: const Size(0, 44),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        side: const BorderSide(color: line),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(0, 48),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
    ),
    dividerTheme: const DividerThemeData(color: line),
    textTheme: const TextTheme(
      displayMedium: TextStyle(
        fontFamily: 'serif',
        fontSize: 58,
        height: 1.1,
        letterSpacing: -2,
        fontWeight: FontWeight.w600,
        color: plum,
      ),
      bodyLarge: TextStyle(
        fontSize: 17,
        height: 1.5,
        letterSpacing: 0.2,
        color: Color(0xFF70455D),
      ),
    ),
  );
}
