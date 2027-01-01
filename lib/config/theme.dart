import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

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
    border: Color(0xFF1E3350),
    navBackground: Color(0xFF0D1B2E),
    navSelected: Color(0xFF38BDF8),
    navUnselected: Color(0xFF94A3B8),
  );

  static const light = MarineColors(
    background: Color(0xFFF4F8FB),
    surface: Color(0xFFFFFFFF),
    card: Color(0xFFFFFFFF),
    textPrimary: Color(0xFF0B1F44),
    textSecondary: Color(0xFF475569),
    accent: Color(0xFF38BDF8),
    border: Color(0xFFE2E8F0),
    navBackground: Color(0xFFFFFFFF),
    navSelected: Color(0xFF0B1F44),
    navUnselected: Color(0xFF475569),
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
  static const Color navy = Color(0xFF0B1F44);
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
  static const Color cyanGlow = Color(0xFF38BDF8);
  static const Color skyBlue = Color(0xFF38BDF8);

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
      scaffoldBackgroundColor: const Color(0xFF07111F),
      primaryColor: navy,
      colorScheme: const ColorScheme.dark(
        primary: Color(0xFF38BDF8),
        secondary: silver,
        surface: Color(0xFF102338),
        error: error,
        onPrimary: Color(0xFF0B1F44),
        onSecondary: Color(0xFF07111F),
        onSurface: Color(0xFFF1F5F9),
        onError: Colors.white,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: const Color(0xFF0D1B2E),
        foregroundColor: const Color(0xFFF1F5F9),
        elevation: 0,
        centerTitle: true,
        titleTextStyle: GoogleFonts.inter(
          color: const Color(0xFFF1F5F9),
          fontSize: 18,
          fontWeight: FontWeight.w600,
        ),
        iconTheme: const IconThemeData(color: Color(0xFF38BDF8)),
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
            return GoogleFonts.inter(
              color: const Color(0xFF38BDF8),
              fontSize: 12,
              fontWeight: FontWeight.w700,
            );
          }
          return GoogleFonts.inter(color: const Color(0xFF94A3B8), fontSize: 12);
        }),
      ),
      drawerTheme: const DrawerThemeData(backgroundColor: Color(0xFF0D1B2E)),
      cardTheme: CardThemeData(
        color: const Color(0xFF102338),
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: const BorderSide(color: Color(0xFF1E3350)),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF38BDF8),
          foregroundColor: const Color(0xFF0B1F44),
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          textStyle: GoogleFonts.inter(fontWeight: FontWeight.w600, fontSize: 15),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: const Color(0xFF38BDF8),
          side: const BorderSide(color: Color(0xFF38BDF8)),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(foregroundColor: const Color(0xFF38BDF8)),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: const Color(0xFF102338),
        hintStyle: const TextStyle(color: Color(0xFF94A3B8)),
        labelStyle: const TextStyle(color: Color(0xFFF1F5F9)),
        prefixIconColor: const Color(0xFF94A3B8),
        suffixIconColor: const Color(0xFF94A3B8),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFF1E3350)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFF1E3350)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFF38BDF8), width: 1.5),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),
      snackBarTheme: const SnackBarThemeData(
        backgroundColor: Color(0xFF102338),
        contentTextStyle: TextStyle(color: Color(0xFFF1F5F9)),
        behavior: SnackBarBehavior.floating,
      ),
      dividerTheme: const DividerThemeData(color: Color(0xFF1E3350)),
      progressIndicatorTheme: const ProgressIndicatorThemeData(color: Color(0xFF38BDF8)),
      textTheme: TextTheme(
        headlineLarge: GoogleFonts.inter(color: const Color(0xFFF1F5F9), fontWeight: FontWeight.w700, fontSize: 28),
        headlineMedium: GoogleFonts.inter(color: const Color(0xFFF1F5F9), fontWeight: FontWeight.w600, fontSize: 22),
        titleLarge: GoogleFonts.inter(color: const Color(0xFFF1F5F9), fontWeight: FontWeight.w600, fontSize: 18),
        titleMedium: GoogleFonts.inter(color: const Color(0xFFE2E8F0), fontWeight: FontWeight.w500, fontSize: 16),
        bodyLarge: GoogleFonts.inter(color: const Color(0xFFE2E8F0), fontSize: 15),
        bodyMedium: GoogleFonts.inter(color: const Color(0xFF94A3B8), fontSize: 14),
        labelLarge: GoogleFonts.inter(color: const Color(0xFFF1F5F9), fontWeight: FontWeight.w600, fontSize: 14),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: const Color(0xFF102338),
        titleTextStyle: GoogleFonts.inter(color: const Color(0xFFF1F5F9), fontSize: 18, fontWeight: FontWeight.w600),
        contentTextStyle: GoogleFonts.inter(color: const Color(0xFFE2E8F0), fontSize: 14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      extensions: const [MarineColors.dark],
    );
  }

  static ThemeData get lightTheme {
    final base = ThemeData.light(useMaterial3: true);
    return base.copyWith(
      scaffoldBackgroundColor: const Color(0xFFF4F8FB),
      primaryColor: navy,
      colorScheme: const ColorScheme.light(
        primary: Color(0xFF0B1F44),
        secondary: Color(0xFF38BDF8),
        surface: Colors.white,
        error: error,
        onPrimary: Colors.white,
        onSecondary: Color(0xFF0B1F44),
        onSurface: Color(0xFF0B1F44),
        onError: Colors.white,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: navy,
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: GoogleFonts.inter(
          color: Colors.white,
          fontSize: 18,
          fontWeight: FontWeight.w600,
        ),
        iconTheme: const IconThemeData(color: Colors.white),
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
            return GoogleFonts.inter(
              color: const Color(0xFF0B1F44),
              fontSize: 12,
              fontWeight: FontWeight.w700,
            );
          }
          return GoogleFonts.inter(color: const Color(0xFF475569), fontSize: 12);
        }),
      ),
      drawerTheme: const DrawerThemeData(backgroundColor: Colors.white),
      cardTheme: CardThemeData(
        color: Colors.white,
        elevation: 1,
        shadowColor: navy.withOpacity(0.06),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: const BorderSide(color: Color(0xFFE2E8F0)),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF38BDF8),
          foregroundColor: const Color(0xFF0B1F44),
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          textStyle: GoogleFonts.inter(fontWeight: FontWeight.w600, fontSize: 15),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: const Color(0xFF38BDF8),
          side: const BorderSide(color: Color(0xFF38BDF8)),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(foregroundColor: const Color(0xFF38BDF8)),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        hintStyle: const TextStyle(color: Color(0xFF64748B)),
        labelStyle: const TextStyle(color: Color(0xFF475569)),
        prefixIconColor: const Color(0xFF64748B),
        suffixIconColor: const Color(0xFF64748B),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFFCBD5E1)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFFCBD5E1)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFF38BDF8), width: 1.5),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),
      snackBarTheme: const SnackBarThemeData(
        backgroundColor: Color(0xFF0B1F44),
        contentTextStyle: TextStyle(color: Colors.white),
        behavior: SnackBarBehavior.floating,
      ),
      dividerTheme: const DividerThemeData(color: Color(0xFFE2E8F0)),
      progressIndicatorTheme: const ProgressIndicatorThemeData(color: Color(0xFF0B1F44)),
      textTheme: TextTheme(
        headlineLarge: GoogleFonts.inter(color: const Color(0xFF0B1F44), fontWeight: FontWeight.w700, fontSize: 28),
        headlineMedium: GoogleFonts.inter(color: const Color(0xFF0B1F44), fontWeight: FontWeight.w600, fontSize: 22),
        titleLarge: GoogleFonts.inter(color: const Color(0xFF0B1F44), fontWeight: FontWeight.w600, fontSize: 18),
        titleMedium: GoogleFonts.inter(color: const Color(0xFF1E293B), fontWeight: FontWeight.w500, fontSize: 16),
        bodyLarge: GoogleFonts.inter(color: const Color(0xFF1E293B), fontSize: 15),
        bodyMedium: GoogleFonts.inter(color: const Color(0xFF475569), fontSize: 14),
        labelLarge: GoogleFonts.inter(color: const Color(0xFF0B1F44), fontWeight: FontWeight.w600, fontSize: 14),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: Colors.white,
        titleTextStyle: GoogleFonts.inter(color: const Color(0xFF0B1F44), fontSize: 18, fontWeight: FontWeight.w600),
        contentTextStyle: GoogleFonts.inter(color: const Color(0xFF1E293B), fontSize: 14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      extensions: const [MarineColors.light],
    );
  }
}
