import 'package:flutter/material.dart';

class AppTheme {
  static const ink = Color(0xFF090D1A);
  static const card = Color(0xFF151B2E);
  static const violet = Color(0xFF7C5CFC);
  static const cyan = Color(0xFF58D5C9);
  static const coral = Color(0xFFFF6B7A);
  static const gold = Color(0xFFE8C66A);

  static final dark = ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    scaffoldBackgroundColor: ink,
    colorScheme: const ColorScheme.dark(
      primary: violet,
      secondary: cyan,
      surface: card,
      error: coral,
    ),
    textTheme: const TextTheme(
      headlineLarge: TextStyle(fontSize: 34, fontWeight: FontWeight.w800),
      headlineMedium: TextStyle(fontSize: 26, fontWeight: FontWeight.w800),
      titleLarge: TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
      bodyLarge: TextStyle(fontSize: 16),
    ),
    cardTheme: CardThemeData(
      color: card,
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
    ),
  );
}
