import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppColors {
  static const Color background    = Color(0xFF0A0A0A);
  static const Color surface       = Color(0xFF141414);
  static const Color surfaceLight  = Color(0xFF1E1E1E);
  static const Color neonGreen     = Color(0xFF39FF14);
  static const Color neonGreenDark = Color(0xFF2BC210);
  static const Color white         = Color(0xFFFFFFFF);
  static const Color grey          = Color(0xFF9E9E9E);
  static const Color greyDark      = Color(0xFF424242);
  static const Color error         = Color(0xFFFF3D3D);
  static const Color cardBorder    = Color(0xFF2A2A2A);
}

class AppTheme {
  static ThemeData get dark {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: AppColors.background,
      colorScheme: const ColorScheme.dark(
        primary:   AppColors.neonGreen,
        secondary: AppColors.neonGreenDark,
        surface:   AppColors.surface,
        error:     AppColors.error,
        onPrimary: AppColors.background,
        onSurface: AppColors.white,
      ),
      textTheme: GoogleFonts.rajdhaniTextTheme(
        const TextTheme(
          displayLarge: TextStyle(color: AppColors.white, fontWeight: FontWeight.w700),
          displayMedium: TextStyle(color: AppColors.white, fontWeight: FontWeight.w700),
          headlineLarge: TextStyle(color: AppColors.white, fontWeight: FontWeight.w700),
          headlineMedium: TextStyle(color: AppColors.white, fontWeight: FontWeight.w600),
          titleLarge: TextStyle(color: AppColors.white, fontWeight: FontWeight.w600),
          titleMedium: TextStyle(color: AppColors.white, fontWeight: FontWeight.w500),
          bodyLarge: TextStyle(color: AppColors.white),
          bodyMedium: TextStyle(color: AppColors.grey),
          labelLarge: TextStyle(color: AppColors.background, fontWeight: FontWeight.w700),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.neonGreen,
          foregroundColor: AppColors.background,
          minimumSize: const Size.fromHeight(54),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          textStyle: GoogleFonts.rajdhani(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            letterSpacing: 1.5,
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.surfaceLight,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.cardBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.cardBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.neonGreen, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.error),
        ),
        hintStyle: const TextStyle(color: AppColors.greyDark),
        labelStyle: const TextStyle(color: AppColors.grey),
        prefixIconColor: AppColors.grey,
        suffixIconColor: AppColors.grey,
      ),
      cardTheme: CardThemeData(
        color: AppColors.surface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: AppColors.cardBorder),
        ),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.background,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: GoogleFonts.rajdhani(
          color: AppColors.white,
          fontSize: 20,
          fontWeight: FontWeight.w700,
          letterSpacing: 2,
        ),
        iconTheme: const IconThemeData(color: AppColors.white),
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: AppColors.surface,
        selectedItemColor: AppColors.neonGreen,
        unselectedItemColor: AppColors.greyDark,
        type: BottomNavigationBarType.fixed,
        elevation: 0,
      ),
      dividerTheme: const DividerThemeData(
        color: AppColors.cardBorder,
        thickness: 1,
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: AppColors.surfaceLight,
        contentTextStyle: const TextStyle(color: AppColors.white),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}
