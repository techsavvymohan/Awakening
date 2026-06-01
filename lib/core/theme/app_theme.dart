import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../constants/app_colors.dart';

class AppTheme {
  static TextTheme buildTextTheme() {
    return TextTheme(
      displayLarge: GoogleFonts.orbitron(
        color: kTextPrimary,
        fontSize: 32,
        fontWeight: FontWeight.bold,
      ),
      displayMedium: GoogleFonts.orbitron(
        color: kTextPrimary,
        fontSize: 24,
        fontWeight: FontWeight.bold,
      ),
      titleLarge: GoogleFonts.orbitron(
        color: kTextPrimary,
        fontSize: 18,
        fontWeight: FontWeight.w600,
      ),
      bodyLarge: GoogleFonts.rajdhani(
        color: kTextPrimary,
        fontSize: 16,
        fontWeight: FontWeight.w500,
      ),
      bodyMedium: GoogleFonts.rajdhani(
        color: kTextSecondary,
        fontSize: 14,
      ),
      labelSmall: GoogleFonts.rajdhani(
        color: kTextSecondary,
        fontSize: 11,
        letterSpacing: 1.2,
      ),
    );
  }

  static ThemeData get darkTheme {
    final base = ThemeData.dark();

    return base.copyWith(
      scaffoldBackgroundColor: kBgPrimary,
      primaryColor: kNeonBlue,
      colorScheme: const ColorScheme.dark(
        primary: kNeonBlue,
        secondary: kNeonViolet,
        surface: kBgCard,
        error: kDangerRed,
      ),
      textTheme: buildTextTheme(),
      
      // No splash or highlight effects on buttons
      splashColor: Colors.transparent,
      highlightColor: Colors.transparent,
      hoverColor: Colors.transparent,

      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
      ),
      
      cardTheme: CardThemeData(
        color: kBgCard,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: kCardBorder, width: 1),
        ),
      ),
      
      // Adjust button themes to have no splash
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          splashFactory: NoSplash.splashFactory,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          splashFactory: NoSplash.splashFactory,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          splashFactory: NoSplash.splashFactory,
        ),
      ),
    );
  }
}
