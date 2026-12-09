import 'package:flutter/material.dart';

class PastelTheme {
  static const Color pink = Color(0xFFFFD6E7);
  static const Color pinkAccent = Color(0xFFF49ABF);
  static const Color lavender = Color(0xFFE6DDFB);
  static const Color cream = Color(0xFFFFF5E6);
  static const Color mint = Color(0xFFD8F3DC);
  static const Color text = Color(0xFF594B55);

  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: cream,
      colorScheme: ColorScheme.fromSeed(
        seedColor: pinkAccent,
        primary: pinkAccent,
        secondary: lavender,
        surface: cream,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white.withValues(alpha: 0.90),
        hintStyle: const TextStyle(color: Colors.grey),
        prefixIconColor: pinkAccent,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: const BorderSide(color: pink, width: 1.5),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: const BorderSide(color: pinkAccent, width: 2),
        ),
      ),
    );
  }
}