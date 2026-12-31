import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Full dark mode only — Navy primary, Silver secondary, Black backgrounds.
class AppTheme {
  static const Color navy = Color(0xFF0A1F44);
  static const Color navyLight = Color(0xFF152A55);
  static const Color navyAccent = Color(0xFF1E3A6E);
  static const Color silver = Color(0xFFC0C7D6);
  static const Color silverDim = Color(0xFF8A93A8);
  static const Color black = Color(0xFF05070D);
  static const Color blackSoft = Color(0xFF0C1018);
  static const Color white = Color(0xFFF5F7FA);
  static const Color success = Color(0xFF2ECC71);
  static const Color warning = Color(0xFFF39C12);
  static const Color error = Color(0xFFE74C3C);
  static const Color aiBadge = Color(0xFF3498DB);

  static ThemeData get darkTheme {
    final base = ThemeData.dark(useMaterial3: true);
    return base.copyWith(
      scaffoldBackgroundColor: black,
      primaryColor: navy,
      colorScheme: const ColorScheme.dark(
        primary: navy,
        secondary: silver,
        surface: navyLight,
        error: error,
        onPrimary: white,
        onSecondary: black,
        onSurface: silver,
        onError: white,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: black,
        foregroundColor: silver,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: GoogleFonts.inter(
          color: white,
          fontSize: 18,
          fontWeight: FontWeight.w600,
        ),
        iconTheme: const IconThemeData(color: silver),
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: blackSoft,
        selectedItemColor: silver,
        unselectedItemColor: silverDim,
        type: BottomNavigationBarType.fixed,
        elevation: 8,
      ),
      drawerTheme: const DrawerThemeData(backgroundColor: navyLight),
      cardTheme: CardThemeData(
        color: navyLight,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(color: navyAccent.withOpacity(0.6)),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: navy,
          foregroundColor: white,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          textStyle: GoogleFonts.inter(fontWeight: FontWeight.w600, fontSize: 15),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: silver,
          side: const BorderSide(color: silver),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(foregroundColor: silver),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: navyLight,
        hintStyle: const TextStyle(color: silverDim),
        labelStyle: const TextStyle(color: silver),
        prefixIconColor: silverDim,
        suffixIconColor: silverDim,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: navyAccent.withOpacity(0.8)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: navyAccent.withOpacity(0.8)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: silver, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: error),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),
      snackBarTheme: const SnackBarThemeData(
        backgroundColor: navyLight,
        contentTextStyle: TextStyle(color: silver),
        behavior: SnackBarBehavior.floating,
      ),
      dividerTheme: DividerThemeData(color: navyAccent.withOpacity(0.6)),
      progressIndicatorTheme: const ProgressIndicatorThemeData(color: silver),
      chipTheme: ChipThemeData(
        backgroundColor: navyLight,
        selectedColor: navy,
        labelStyle: const TextStyle(color: silver),
        secondaryLabelStyle: const TextStyle(color: white),
        side: BorderSide(color: navyAccent.withOpacity(0.5)),
      ),
      textTheme: TextTheme(
        headlineLarge: GoogleFonts.inter(color: white, fontWeight: FontWeight.w700, fontSize: 28),
        headlineMedium: GoogleFonts.inter(color: white, fontWeight: FontWeight.w600, fontSize: 22),
        titleLarge: GoogleFonts.inter(color: white, fontWeight: FontWeight.w600, fontSize: 18),
        titleMedium: GoogleFonts.inter(color: silver, fontWeight: FontWeight.w500, fontSize: 16),
        bodyLarge: GoogleFonts.inter(color: silver, fontSize: 15),
        bodyMedium: GoogleFonts.inter(color: silverDim, fontSize: 14),
        labelLarge: GoogleFonts.inter(color: white, fontWeight: FontWeight.w600, fontSize: 14),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: navyLight,
        titleTextStyle: GoogleFonts.inter(color: white, fontSize: 18, fontWeight: FontWeight.w600),
        contentTextStyle: GoogleFonts.inter(color: silver, fontSize: 14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
    );
  }
}

