import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Adaptive colours for MarineID.
/// Use these instead of hardcoded white/silver so light and dark both work.
class MarineColors extends ThemeExtension<MarineColors> {
  final Color background;
  final Color surface;
  final Color card;
  final Color textPrimary;
  final Color textSecondary;
  final Color accent;
  final Color border;
  final Color navBackground;
  final Color navSelected;
  final Color navUnselected;

  const MarineColors({
    required this.background,
    required this.surface,
    required this.card,
    required this.textPrimary,
    required this.textSecondary,
    required this.accent,
    required this.border,
    required this.navBackground,
    required this.navSelected,
    required this.navUnselected,
  });

  static MarineColors of(BuildContext context) {
    return Theme.of(context).extension<MarineColors>() ?? MarineColors.dark;
  }

  static const dark = MarineColors(
    background: Color(0xFF07111F),
    surface: Color(0xFF0B1D33),
    card: Color(0xFF102338),
    textPrimary: Color(0xFFF1F5F9),
    textSecondary: Color(0xFF94A3B8),
    accent: Color(0xFF38BDF8),
    border: Color(0xFF1E3A5F),
    navBackground: Color(0xFF0B1D33),
    navSelected: Color(0xFF38BDF8),
    navUnselected: Color(0xFF94A3B8),
  );

  static const light = MarineColors(
    background: Color(0xFFF4F8FB),
    surface: Color(0xFFFFFFFF),
    card: Color(0xFFFFFFFF),
    textPrimary: Color(0xFF0F172A),
    textSecondary: Color(0xFF475569),
    accent: Color(0xFF0E7490),
    border: Color(0xFFDCE6EF),
    navBackground: Color(0xFFFFFFFF),
    navSelected: Color(0xFF0B2545),
    navUnselected: Color(0xFF64748B),
  );

  @override
  MarineColors copyWith({
    Color? background,
    Color? surface,
    Color? card,
    Color? textPrimary,
    Color? textSecondary,
    Color? accent,
    Color? border,
    Color? navBackground,
    Color? navSelected,
    Color? navUnselected,
  }) {
    return MarineColors(
      background: background ?? this.background,
      surface: surface ?? this.surface,
      card: card ?? this.card,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      accent: accent ?? this.accent,
      border: border ?? this.border,
      navBackground: navBackground ?? this.navBackground,
      navSelected: navSelected ?? this.navSelected,
      navUnselected: navUnselected ?? this.navUnselected,
    );
  }

  @override
  MarineColors lerp(ThemeExtension<MarineColors>? other, double t) {
    if (other is! MarineColors) return this;
    return MarineColors(
      background: Color.lerp(background, other.background, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      card: Color.lerp(card, other.card, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      accent: Color.lerp(accent, other.accent, t)!,
      border: Color.lerp(border, other.border, t)!,
      navBackground: Color.lerp(navBackground, other.navBackground, t)!,
      navSelected: Color.lerp(navSelected, other.navSelected, t)!,
      navUnselected: Color.lerp(navUnselected, other.navUnselected, t)!,
    );
  }
}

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
  static const Color cyanGlow = Color(0xFF4FC3F7);
  static const Color oceanCyan = Color(0xFF0096C7);

  static Color bg(BuildContext c) => MarineColors.of(c).background;
  static Color surface(BuildContext c) => MarineColors.of(c).surface;
  static Color card(BuildContext c) => MarineColors.of(c).card;
  static Color text(BuildContext c) => MarineColors.of(c).textPrimary;
  static Color textDim(BuildContext c) => MarineColors.of(c).textSecondary;
  static Color accent(BuildContext c) => MarineColors.of(c).accent;
  static Color border(BuildContext c) => MarineColors.of(c).border;

  static ThemeData get darkTheme {
    final base = ThemeData.dark(useMaterial3: true);
    return base.copyWith(
      scaffoldBackgroundColor: MarineColors.dark.background,
      primaryColor: navy,
      colorScheme: const ColorScheme.dark(
        primary: cyanGlow,
        secondary: silver,
        surface: Color(0xFF152A55),
        error: error,
        onPrimary: Color(0xFF05070D),
        onSecondary: Color(0xFF05070D),
        onSurface: Color(0xFFF5F7FA),
        onError: Colors.white,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: MarineColors.dark.surface,
        foregroundColor: MarineColors.dark.textPrimary,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: GoogleFonts.dmSans(
          color: MarineColors.dark.textPrimary,
          fontSize: 18,
          fontWeight: FontWeight.w600,
        ),
        iconTheme: const IconThemeData(color: cyanGlow),
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: Color(0xFF0A1F44),
        selectedItemColor: cyanGlow,
        unselectedItemColor: silverDim,
        type: BottomNavigationBarType.fixed,
        elevation: 8,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: const Color(0xFF0D1B2E),
        indicatorColor: const Color(0xFF123A5A),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return const IconThemeData(color: Color(0xFF38BDF8));
          }
          return const IconThemeData(color: Color(0xFF94A3B8));
        }),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return GoogleFonts.dmSans(color: const Color(0xFF38BDF8), fontSize: 12, fontWeight: FontWeight.w700);
          }
          return GoogleFonts.dmSans(color: const Color(0xFF94A3B8), fontSize: 12);
        }),
      ),
      drawerTheme: const DrawerThemeData(backgroundColor: Color(0xFF0A1F44)),
      cardTheme: CardThemeData(
        color: MarineColors.dark.card,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(color: MarineColors.dark.border.withOpacity(0.6)),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: cyanGlow,
          foregroundColor: const Color(0xFF05070D),
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          textStyle: GoogleFonts.dmSans(fontWeight: FontWeight.w600, fontSize: 15),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: cyanGlow,
          side: const BorderSide(color: cyanGlow),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(foregroundColor: cyanGlow),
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
          borderSide: const BorderSide(color: cyanGlow, width: 1.5),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),
      snackBarTheme: const SnackBarThemeData(
        backgroundColor: navyLight,
        contentTextStyle: TextStyle(color: silver),
        behavior: SnackBarBehavior.floating,
      ),
      dividerTheme: DividerThemeData(color: navyAccent.withOpacity(0.6)),
      progressIndicatorTheme: const ProgressIndicatorThemeData(color: cyanGlow),
      textTheme: TextTheme(
        headlineLarge: GoogleFonts.fraunces(color: white, fontWeight: FontWeight.w500, fontSize: 34, height: 1.15),
        headlineMedium: GoogleFonts.fraunces(color: white, fontWeight: FontWeight.w500, fontSize: 32, height: 1.15),
        titleLarge: GoogleFonts.dmSans(color: white, fontWeight: FontWeight.w600, fontSize: 18),
        titleMedium: GoogleFonts.dmSans(color: silver, fontWeight: FontWeight.w500, fontSize: 16),
        bodyLarge: GoogleFonts.dmSans(color: silver, fontSize: 15),
        bodyMedium: GoogleFonts.dmSans(color: silverDim, fontSize: 14),
        labelLarge: GoogleFonts.dmSans(color: white, fontWeight: FontWeight.w600, fontSize: 14),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: navyLight,
        titleTextStyle: GoogleFonts.dmSans(color: white, fontSize: 18, fontWeight: FontWeight.w600),
        contentTextStyle: GoogleFonts.dmSans(color: silver, fontSize: 14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      extensions: const [MarineColors.dark],
    );
  }

  static ThemeData get lightTheme {
    final base = ThemeData.light(useMaterial3: true);
    return base.copyWith(
      scaffoldBackgroundColor: MarineColors.light.background,
      primaryColor: navy,
      colorScheme: const ColorScheme.light(
        primary: navy,
        secondary: oceanCyan,
        surface: Colors.white,
        error: error,
        onPrimary: Colors.white,
        onSecondary: Colors.white,
        onSurface: Color(0xFF0A1F44),
        onError: Colors.white,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: navy,
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: GoogleFonts.dmSans(
          color: Colors.white,
          fontSize: 18,
          fontWeight: FontWeight.w600,
        ),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: Colors.white,
        selectedItemColor: navy,
        unselectedItemColor: Color(0xFF6B7280),
        type: BottomNavigationBarType.fixed,
        elevation: 8,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: Colors.white,
        indicatorColor: const Color(0xFF38BDF8),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return const IconThemeData(color: Color(0xFF0B1F44));
          }
          return const IconThemeData(color: Color(0xFF475569));
        }),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return GoogleFonts.dmSans(color: const Color(0xFF0B1F44), fontSize: 12, fontWeight: FontWeight.w700);
          }
          return GoogleFonts.dmSans(color: const Color(0xFF475569), fontSize: 12);
        }),
      ),
      drawerTheme: const DrawerThemeData(backgroundColor: Colors.white),
      cardTheme: CardThemeData(
        color: Colors.white,
        elevation: 1,
        shadowColor: navy.withOpacity(0.08),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: const BorderSide(color: Color(0xFFE2E8F0)),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: navy,
          foregroundColor: Colors.white,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          textStyle: GoogleFonts.dmSans(fontWeight: FontWeight.w600, fontSize: 15),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: navy,
          side: const BorderSide(color: navy),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(foregroundColor: navy),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: const Color(0xFFF1F5F9),
        hintStyle: const TextStyle(color: Color(0xFF9CA3AF)),
        labelStyle: const TextStyle(color: Color(0xFF4A5568)),
        prefixIconColor: const Color(0xFF6B7280),
        suffixIconColor: const Color(0xFF6B7280),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: navy, width: 1.5),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),
      snackBarTheme: const SnackBarThemeData(
        backgroundColor: navy,
        contentTextStyle: TextStyle(color: Colors.white),
        behavior: SnackBarBehavior.floating,
      ),
      dividerTheme: const DividerThemeData(color: Color(0xFFE2E8F0)),
      progressIndicatorTheme: const ProgressIndicatorThemeData(color: navy),
      textTheme: TextTheme(
        headlineLarge: GoogleFonts.fraunces(color: const Color(0xFF0A1F44), fontWeight: FontWeight.w500, fontSize: 34, height: 1.15),
        headlineMedium: GoogleFonts.fraunces(color: const Color(0xFF0A1F44), fontWeight: FontWeight.w500, fontSize: 32, height: 1.15),
        titleLarge: GoogleFonts.dmSans(color: const Color(0xFF0A1F44), fontWeight: FontWeight.w600, fontSize: 18),
        titleMedium: GoogleFonts.dmSans(color: const Color(0xFF1A365D), fontWeight: FontWeight.w500, fontSize: 16),
        bodyLarge: GoogleFonts.dmSans(color: const Color(0xFF2D3748), fontSize: 15),
        bodyMedium: GoogleFonts.dmSans(color: const Color(0xFF4A5568), fontSize: 14),
        labelLarge: GoogleFonts.dmSans(color: const Color(0xFF0A1F44), fontWeight: FontWeight.w600, fontSize: 14),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: Colors.white,
        titleTextStyle: GoogleFonts.dmSans(color: const Color(0xFF0A1F44), fontSize: 18, fontWeight: FontWeight.w600),
        contentTextStyle: GoogleFonts.dmSans(color: const Color(0xFF2D3748), fontSize: 14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      extensions: const [MarineColors.light],
    );
  }
}