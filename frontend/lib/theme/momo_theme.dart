import 'package:flutter/material.dart';

class MoMoColors {
  // MTN MoMo Brand Colors
  static const Color yellow = Color(0xFFFFCC00);
  static const Color yellowLight = Color(0xFFFFE066);
  static const Color yellowDark = Color(0xFFE5B800);
  
  // Backgrounds & Surfaces (Premium Deep Dark Navy)
  static const Color navyBackground = Color(0xFF0A192F);
  static const Color navyDeep = Color(0xFF0E223D);
  static const Color cardNavy = Color(0xFF132A4A);
  static const Color surfaceLight = Color(0xFF1B3860);
  static const Color borderSubtle = Color(0xFF234472);

  // Text Colors
  static const Color textPrimary = Color(0xFFFFFFFF);
  static const Color textSecondary = Color(0xFF94A3B8);
  static const Color textMuted = Color(0xFF64748B);
  static const Color textDark = Color(0xFF0F172A);

  // Status & Tier Colors
  static const Color bronze = Color(0xFFD97706);
  static const Color bronzeLight = Color(0xFFFDE68A);
  
  static const Color silver = Color(0xFF94A3B8);
  static const Color silverLight = Color(0xFFE2E8F0);
  
  static const Color gold = Color(0xFFF59E0B);
  static const Color goldLight = Color(0xFFFEF3C7);
  
  static const Color platinum = Color(0xFF06B6D4);
  static const Color platinumLight = Color(0xFFCFFAFE);

  // Functional Accents
  static const Color success = Color(0xFF10B981);
  static const Color successLight = Color(0xFFD1FAE5);
  static const Color warning = Color(0xFFF59E0B);
  static const Color danger = Color(0xFFEF4444);
  static const Color error = Color(0xFFEF4444);
  static const Color info = Color(0xFF3B82F6);
  static const Color purple = Color(0xFF8B5CF6);
}

class MoMoTheme {
  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: MoMoColors.navyBackground,
      primaryColor: MoMoColors.yellow,
      colorScheme: const ColorScheme.dark(
        primary: MoMoColors.yellow,
        secondary: MoMoColors.platinum,
        surface: MoMoColors.cardNavy,
        background: MoMoColors.navyBackground,
        error: MoMoColors.danger,
        onPrimary: MoMoColors.textDark,
        onSurface: MoMoColors.textPrimary,
      ),
      fontFamily: 'Inter',
      cardTheme: const CardThemeData(
        color: MoMoColors.cardNavy,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(20)),
          side: BorderSide(color: MoMoColors.borderSubtle, width: 1),
        ),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: MoMoColors.navyBackground,
        elevation: 0,
        centerTitle: true,
        iconTheme: IconThemeData(color: MoMoColors.textPrimary),
        titleTextStyle: TextStyle(
          color: MoMoColors.textPrimary,
          fontSize: 18,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.2,
        ),
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: MoMoColors.navyDeep,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
      ),
    );
  }

  // Box Decorations
  static BoxDecoration cardDecoration({
    Color? color,
    BorderRadius? borderRadius,
    Border? border,
    bool glow = false,
    Color glowColor = MoMoColors.yellow,
  }) {
    return BoxDecoration(
      color: color ?? MoMoColors.cardNavy,
      borderRadius: borderRadius ?? BorderRadius.circular(20),
      border: border ?? Border.all(color: MoMoColors.borderSubtle, width: 1),
      boxShadow: glow
          ? [
              BoxShadow(
                color: glowColor.withOpacity(0.18),
                blurRadius: 24,
                spreadRadius: 2,
                offset: const Offset(0, 8),
              ),
            ]
          : [
              BoxShadow(
                color: Colors.black.withOpacity(0.25),
                blurRadius: 16,
                offset: const Offset(0, 4),
              ),
            ],
    );
  }

  static BoxDecoration get walletCardDecoration => BoxDecoration(
    gradient: const LinearGradient(
      colors: [Color(0xFF1E3A5F), Color(0xFF0F233D)],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    ),
    borderRadius: BorderRadius.circular(20),
    border: Border.all(color: MoMoColors.yellow.withOpacity(0.35), width: 1.2),
    boxShadow: [
      BoxShadow(
        color: MoMoColors.yellow.withOpacity(0.08),
        blurRadius: 20,
        offset: const Offset(0, 6),
      ),
    ],
  );

  static BoxDecoration get creditCardDecoration => BoxDecoration(
    gradient: const LinearGradient(
      colors: [Color(0xFF162E4E), Color(0xFF0E1E34)],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    ),
    borderRadius: BorderRadius.circular(20),
    border: Border.all(color: MoMoColors.yellow.withOpacity(0.4), width: 1.2),
    boxShadow: [
      BoxShadow(
        color: MoMoColors.yellow.withOpacity(0.12),
        blurRadius: 20,
        offset: const Offset(0, 8),
      ),
    ],
  );

  static BoxDecoration gradientBadge(List<Color> colors) {
    return BoxDecoration(
      gradient: LinearGradient(
        colors: colors,
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      borderRadius: BorderRadius.circular(30),
      boxShadow: [
        BoxShadow(
          color: colors.last.withOpacity(0.35),
          blurRadius: 10,
          offset: const Offset(0, 3),
        ),
      ],
    );
  }
}
