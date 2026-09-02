import 'package:flutter/material.dart';

class MoMoColors {
  // Official MoCredit Brand Colors (from Brand Identity)
  static const Color teal        = Color(0xFF008B8F);   // Brand Primary Teal (#008B8F)
  static const Color tealAccent  = Color(0xFF00C2CB);   // Bright Cyan Accent (#00C2CB)
  static const Color tealLight   = Color(0xFFE6F7F7);   // Teal Tint
  static const Color tealDark    = Color(0xFF006D70);   // Dark Teal

  static const Color yellow      = Color(0xFFFFD100);   // MTN & MoCredit Yellow (#FFD100)
  static const Color yellowLight = Color(0xFFFFFBE6);   // Warm Yellow Tint
  static const Color yellowDark  = Color(0xFFE5BC00);   // Dark Gold

  static const Color darkNavy    = Color(0xFF041B26);   // Brand Deep Navy (#041B26)
  static const Color petrolDark  = Color(0xFF06212D);   // Hero Card Deep Teal-Navy
  static const Color petrolCard  = Color(0xFF092C3D);   // Hero Surface

  // Crisp White Surfaces & Backgrounds
  static const Color navyBackground = Color(0xFFFFFFFF); // Clean White Background
  static const Color navyDeep       = Color(0xFFF8FAFC); // Clean Off-White Background
  static const Color cardNavy       = Color(0xFFFFFFFF); // Pure White Cards
  static const Color surfaceLight   = Color(0xFFF1F5F9); // Light Gray Input / Pills
  static const Color borderSubtle   = Color(0xFFE2E8F0); // Subtle Border

  // Typography Tokens
  static const Color textPrimary   = Color(0xFF0F172A);  // Deep Slate (#0F172A)
  static const Color textSecondary = Color(0xFF64748B);  // Muted Slate (#64748B)
  static const Color textMuted     = Color(0xFF94A3B8);  // Caption Slate
  static const Color textDark      = Color(0xFF041B26);  // Deep Dark

  // Hierarchical Tier Colors
  static const Color tier1Start   = Color(0xFF008B8F);  // Tier 1: START (Teal)
  static const Color tier2Grow    = Color(0xFF0284C7);  // Tier 2: GROW (Sky/Blue)
  static const Color tier3Thrive  = Color(0xFFFFD100);  // Tier 3: THRIVE (MTN Yellow/Gold)
  static const Color tier4Prime   = Color(0xFF8B5CF6);  // Tier 4: PRIME (Royal Purple/Violet)

  // Legacy aliases
  static const Color bronze   = Color(0xFF008B8F);
  static const Color silver   = Color(0xFF0284C7);
  static const Color gold     = Color(0xFFFFD100);
  static const Color platinum = Color(0xFF8B5CF6);

  // Functional Accents
  static const Color success      = Color(0xFF10B981);
  static const Color successLight = Color(0xFFD1FAE5);
  static const Color warning      = Color(0xFFF59E0B);
  static const Color danger       = Color(0xFFEF4444);
  static const Color error        = Color(0xFFEF4444);
  static const Color info         = Color(0xFF008B8F);
  static const Color purple       = Color(0xFF8B5CF6);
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
