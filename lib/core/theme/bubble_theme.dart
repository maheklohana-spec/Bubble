import 'package:flutter/material.dart';

abstract final class BubbleTheme {
  static const blush = Color(0xFFFCEAF0);
  static const plum = Color(0xFF5E103B);
  static const rose = Color(0xFFE2597A);

  static final light = ThemeData(
    colorScheme: ColorScheme.fromSeed(
      seedColor: plum,
      surface: Colors.white,
      primary: plum,
      secondary: rose,
    ),
    scaffoldBackgroundColor: blush,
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
