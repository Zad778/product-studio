import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  static ThemeData get darkTheme {
    return ThemeData(
      brightness: Brightness.dark,
      primaryColor: const Color(0xFF00ADB5),
      scaffoldBackgroundColor: const Color(0xFF222831),
      appBarTheme: const AppBarTheme(
        backgroundColor: Color(0xFF393E46),
        elevation: 0,
        centerTitle: true,
        titleTextStyle: TextStyle(
          color: Color(0xFFEEEEEE),
          fontSize: 20,
          fontWeight: FontWeight.bold,
        ),
      ),
      colorScheme: const ColorScheme.dark(
        primary: Color(0xFF00ADB5),
        secondary: Color(0xFF393E46),
        surface: Color(0xFF393E46),
        background: Color(0xFF222831),
        onPrimary: Colors.white,
        onSurface: Color(0xFFEEEEEE),
      ),
      fontFamily: GoogleFonts.cairo().fontFamily,
      cardTheme: CardThemeData(
        color: const Color(0xFF393E46),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        elevation: 4,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF00ADB5),
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          padding: const EdgeInsets.symmetric(vertical: 16),
          textStyle: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}
