import 'package:flutter/material.dart';

class MoMoColors {
  // MTN MoMo Brand
  static const Color yellow = Color(0xFFFFCC00);
  static const Color yellowLight = Color(0xFFFFF3B0);
  static const Color yellowDark = Color(0xFFE5B800);

  // Light Backgrounds & Surfaces (MTN MoMo white style)
  static const Color navyBackground = Color(0xFFFFFFFF);   // White app background
  static const Color navyDeep       = Color(0xFFF0F2F5);   // Section backgrounds
  static const Color cardNavy       = Color(0xFFF8F9FB);   // Cards
  static const Color surfaceLight   = Color(0xFFEFF1F5);   // Input fills / pressed states
  static const Color borderSubtle   = Color(0xFFE2E6ED);   // Dividers / borders

  // Text Colors (dark on white)
  static const Color textPrimary   = Color(0xFF111827);    // Near-black headlines
  static const Color textSecondary = Color(0xFF6B7280);    // Sub-labels
  static const Color textMuted     = Color(0xFF9CA3AF);    // Captions
  static const Color textDark      = Color(0xFF111827);    // Alias for onYellow

  // Tier Colors
  static const Color bronze      = Color(0xFFD97706);
  static const Color bronzeLight = Color(0xFFFDE68A);
  static const Color silver      = Color(0xFF94A3B8);
  static const Color silverLight = Color(0xFFE2E8F0);
  static const Color gold        = Color(0xFFF59E0B);
  static const Color goldLight   = Color(0xFFFEF3C7);
  static const Color platinum    = Color(0xFF0891B2);
  static const Color platinumLight = Color(0xFFCFFAFE);

  // Functional Accents & Blue-Green Tone
  static const Color blueGreen      = Color(0xFF0D9488);   // Vibrant Teal / Blue-Green
  static const Color blueGreenLight = Color(0xFFCCFBF1);   // Soft Blue-Green background
  static const Color blueGreenDark  = Color(0xFF115E59);   // Deep Blue-Green text/border
  static const Color cyanTeal       = Color(0xFF06B6D4);   // Electric Cyan
  static const Color success        = Color(0xFF10B981);
  static const Color successLight   = Color(0xFFD1FAE5);
  static const Color warning        = Color(0xFFF59E0B);
  static const Color danger         = Color(0xFFEF4444);
  static const Color error          = Color(0xFFEF4444);
  static const Color info           = Color(0xFF0284C7);
  static const Color purple         = Color(0xFF8B5CF6);

  // Gradient definitions
  static const List<Color> blueGreenGradient = [
    Color(0xFF0D9488),
    Color(0xFF0284C7),
  ];
  static const List<Color> emeraldBlueGradient = [
    Color(0xFF10B981),
    Color(0xFF0D9488),
  ];
}


class MoMoTheme {
  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      scaffoldBackgroundColor: MoMoColors.navyBackground,
      primaryColor: MoMoColors.yellow,
      colorScheme: const ColorScheme.light(
        primary: MoMoColors.yellow,
        secondary: MoMoColors.platinum,
        surface: MoMoColors.cardNavy,
        error: MoMoColors.danger,
        onPrimary: MoMoColors.textDark,
        onSurface: MoMoColors.textPrimary,
      ),
      fontFamily: 'Inter',
      cardTheme: CardThemeData(
        color: MoMoColors.cardNavy,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: const BorderRadius.all(Radius.circular(20)),
          side: BorderSide(color: MoMoColors.borderSubtle, width: 1),
        ),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: MoMoColors.navyBackground,
        elevation: 0,
        scrolledUnderElevation: 0,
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
        backgroundColor: MoMoColors.navyBackground,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
      ),
      dividerTheme: const DividerThemeData(color: MoMoColors.borderSubtle),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: MoMoColors.surfaceLight,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
        hintStyle: const TextStyle(color: MoMoColors.textMuted),
      ),
    );
  }

  // Keep darkTheme alias pointing to lightTheme so main.dart needs no change
  static ThemeData get darkTheme => lightTheme;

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
                color: glowColor.withOpacity(0.22),
                blurRadius: 20,
                spreadRadius: 2,
                offset: const Offset(0, 6),
              ),
            ]
          : [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 10,
                offset: const Offset(0, 2),
              ),
            ],
    );
  }

  static BoxDecoration get walletCardDecoration => BoxDecoration(
    gradient: const LinearGradient(
      colors: [Color(0xFFFFCC00), Color(0xFFFFB300)],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    ),
    borderRadius: BorderRadius.circular(20),
    boxShadow: [
      BoxShadow(
        color: MoMoColors.yellow.withOpacity(0.35),
        blurRadius: 18,
        offset: const Offset(0, 6),
      ),
    ],
  );

  static BoxDecoration get creditCardDecoration => BoxDecoration(
    color: MoMoColors.cardNavy,
    borderRadius: BorderRadius.circular(20),
    border: Border.all(color: MoMoColors.yellow.withOpacity(0.5), width: 1.5),
    boxShadow: [
      BoxShadow(
        color: MoMoColors.yellow.withOpacity(0.10),
        blurRadius: 14,
        offset: const Offset(0, 4),
      ),
    ],
  );

  static BoxDecoration get blueGreenCardDecoration => BoxDecoration(
    gradient: const LinearGradient(
      colors: [Color(0xFF0D9488), Color(0xFF0284C7)],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    ),
    borderRadius: BorderRadius.circular(20),
    boxShadow: [
      BoxShadow(
        color: MoMoColors.blueGreen.withOpacity(0.30),
        blurRadius: 18,
        offset: const Offset(0, 6),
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
          color: colors.last.withOpacity(0.3),
          blurRadius: 8,
          offset: const Offset(0, 3),
        ),
      ],
    );
  }
}
