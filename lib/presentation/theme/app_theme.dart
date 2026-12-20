import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  // Colors
  static const primaryColor = Color(0xFF637DA8);
  static const titleColor = Color(0xFF233B60);
  static const secondaryColor = Color(0xFF718096);
  static const backgroundColor = Color(0xFFFFFFFF);
  static const borderColor = Color(0xFFDCE4F0);
  static const surfaceColor = Color(0xFFF7F9FC);
  static const primaryLightColor = Color(0xFFE8EEF7);

  static final ThemeData lightTheme = ThemeData(
    useMaterial3: true,

    scaffoldBackgroundColor: backgroundColor,

    // Color Scheme
    colorScheme: ColorScheme.fromSeed(
      seedColor: primaryColor,
      primary: primaryColor,
      surface: backgroundColor,
    ),

    // Typography
    textTheme: GoogleFonts.poppinsTextTheme(
      const TextTheme(
        headlineLarge: TextStyle(
          fontSize: 32,
          fontWeight: FontWeight.bold,
          color: titleColor,
        ),

        headlineMedium: TextStyle(
          fontSize: 26,
          fontWeight: FontWeight.w600,
          color: titleColor,
        ),

        titleLarge: TextStyle(
          fontSize: 22,
          fontWeight: FontWeight.w600,
          color: titleColor,
        ),

        titleMedium: TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.w500,
          color: titleColor,
        ),

        bodyLarge: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w400,
          color: titleColor,
        ),

        bodyMedium: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w400,
          color: secondaryColor,
        ),

        bodySmall: TextStyle(fontSize: 12, color: secondaryColor),
      ),
    ),

    // Elevated Buttons
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: primaryColor,
        foregroundColor: Colors.white,
        minimumSize: const Size(0, 52),
        elevation: 0,

        textStyle: GoogleFonts.poppins(
          fontSize: 16,
          fontWeight: FontWeight.w600,
        ),

        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    ),

    // Input Fields
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: surfaceColor,

      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),

      hintStyle: GoogleFonts.poppins(fontSize: 14, color: secondaryColor),

      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),

      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: borderColor),
      ),

      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: primaryColor, width: 1.5),
      ),
    ),

    // Choice Chips
    chipTheme: ChipThemeData(
      backgroundColor: primaryLightColor,
      selectedColor: primaryColor,
      showCheckmark: false,
      side: BorderSide.none,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      labelPadding: const EdgeInsets.symmetric(horizontal: 8),
    ),
  );
}
