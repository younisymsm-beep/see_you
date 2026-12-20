import 'package:flutter/material.dart';

class AppTheme {
  static const Color background = Color(0xFF0B141A);
  static const Color surface = Color(0xFF1A252C);
  static const Color primaryGreen = Color(0xFF25D366);
  static const Color darkGreen = Color(0xFF0F3B27);
  static const Color textPrimary = Colors.white;
  static const Color textSecondary = Color(0xFF8696A0);
  static const Color danger = Color(0xFFFF5A5F);

  static ThemeData darkTheme = ThemeData(
    brightness: Brightness.dark,
    scaffoldBackgroundColor: background,
    primaryColor: primaryGreen,
    colorScheme: const ColorScheme.dark(
      primary: primaryGreen,
      secondary: primaryGreen,
      surface: surface,
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: background,
      elevation: 0,
      titleTextStyle: TextStyle(
        color: textPrimary,
        fontSize: 22,
        fontWeight: FontWeight.bold,
      ),
      iconTheme: IconThemeData(color: textPrimary),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: surface,
      hintStyle: const TextStyle(color: textSecondary),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(24),
        borderSide: BorderSide.none,
      ),
    ),
  );
}
