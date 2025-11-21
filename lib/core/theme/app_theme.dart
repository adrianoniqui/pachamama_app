import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  // Color Palette
  static const Color oxfordBlue = Color(0xFF0B132B);
  static const Color spaceCadet = Color(0xFF1C2541);
  static const Color yInMnBlue = Color(0xFF3A506B);
  static const Color jordyBlue = Color(
    0xFF89B0AE,
  ); // Using a variant for better contrast if needed, or close to #8AB9F1
  static const Color lavender = Color(0xFFCDB4DB); // Or a specific lavender hex

  // Adjusted Palette based on common "Oxford Blue" schemes for better UI
  // Primary: Lavender / Jordy Blue for actions
  // Background: Oxford Blue
  // Surface: Space Cadet

  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: oxfordBlue,
      primaryColor: jordyBlue,
      colorScheme: const ColorScheme.dark(
        primary: jordyBlue,
        secondary: lavender,
        surface: spaceCadet,
        background: oxfordBlue,
        onPrimary: oxfordBlue,
        onSecondary: oxfordBlue,
        onSurface: Colors.white,
        onBackground: Colors.white,
      ),
      textTheme: GoogleFonts.outfitTextTheme(
        ThemeData.dark().textTheme,
      ).apply(bodyColor: Colors.white, displayColor: Colors.white),
      cardTheme: CardThemeData(
        color: spaceCadet,
        elevation: 4,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: oxfordBlue,
        elevation: 0,
        centerTitle: true,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: jordyBlue,
          foregroundColor: oxfordBlue,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: spaceCadet,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: jordyBlue, width: 2),
        ),
        labelStyle: const TextStyle(color: jordyBlue),
        hintStyle: TextStyle(color: Colors.white.withOpacity(0.5)),
      ),
    );
  }
}
