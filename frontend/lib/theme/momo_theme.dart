import 'package:flutter/material.dart';

class MoMoColors {
  // ── 1. DARK CYAN & CYAN ACCENTS ──────────────────────────────────────────
  static const Color darkCyan    = Color(0xFF006D70);   // Primary Dark Cyan (#006D70)
  static const Color teal        = Color(0xFF008B8F);   // Mid Cyan / Teal (#008B8F)
  static const Color tealAccent  = Color(0xFF00C2CB);   // Vibrant Bright Cyan (#00C2CB)
  static const Color tealLight   = Color(0xFFE6F8F8);   // Soft Cyan Tint
  static const Color tealDark    = Color(0xFF004D50);   // Deep Dark Cyan

  // ── 2. VIBRANT YELLOW & GOLD ACCENTS ─────────────────────────────────────
  static const Color yellow      = Color(0xFFFFD100);   // MTN & MoCredit Yellow (#FFD100)
  static const Color yellowLight = Color(0xFFFFFBE6);   // Warm Yellow Tint
  static const Color yellowDark  = Color(0xFFE5BC00);   // Dark Gold / Amber

  // ── 3. CLEAN WHITE & CONTRAST SURFACES ───────────────────────────────────
  static const Color navyBackground = Color(0xFFFFFFFF); // Clean White Background
  static const Color navyDeep       = Color(0xFFF8FAFC); // Clean Off-White Background
  static const Color cardNavy       = Color(0xFFFFFFFF); // Pure White Cards
  static const Color surfaceLight   = Color(0xFFF1F6F8); // Light Cyan-Gray Fill
  static const Color borderSubtle   = Color(0xFFE2EBEF); // Subtle Border

  // Deep Contrast & Hero Surfaces
  static const Color darkNavy    = Color(0xFF041B26);   // Brand Deep Navy-Cyan (#041B26)
  static const Color petrolDark  = Color(0xFF06212D);   // Deep Cyan-Navy Hero Card
  static const Color petrolCard  = Color(0xFF092C3D);   // Deep Cyan Surface

  // Typography Tokens
  static const Color textPrimary   = Color(0xFF0F172A);  // Deep Slate
  static const Color textSecondary = Color(0xFF5B6E7D);  // Muted Cyan-Slate
  static const Color textMuted     = Color(0xFF8FA1AF);  // Caption Slate
  static const Color textDark      = Color(0xFF041B26);  // Deep Dark

  // Hierarchical Tier Progression (Dark Cyan -> Mid Cyan -> Yellow -> Electric Cyan)
  static const Color tier1Start   = Color(0xFF006D70);  // Tier 1: START (Dark Cyan)
  static const Color tier2Grow    = Color(0xFF008B8F);  // Tier 2: GROW (Mid Cyan)
  static const Color tier3Thrive  = Color(0xFFFFD100);  // Tier 3: THRIVE (MoCredit Yellow)
  static const Color tier4Prime   = Color(0xFF00C2CB);  // Tier 4: PRIME (Bright Electric Cyan)

  // Legacy aliases
  static const Color bronze   = Color(0xFF006D70);
  static const Color silver   = Color(0xFF008B8F);
  static const Color gold     = Color(0xFFFFD100);
  static const Color platinum = Color(0xFF00C2CB);

  // Functional Accents
  static const Color success      = Color(0xFF008B8F);
  static const Color successLight = Color(0xFFE6F8F8);
  static const Color warning      = Color(0xFFFFD100);
  static const Color danger       = Color(0xFFEF4444);
  static const Color error        = Color(0xFFEF4444);
  static const Color info         = Color(0xFF008B8F);
  static const Color purple       = Color(0xFF008B8F);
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
    Color glowColor = MoMoColors.teal,
  }) {
    return BoxDecoration(
      color: color ?? MoMoColors.cardNavy,
      borderRadius: borderRadius ?? BorderRadius.circular(20),
      border: border ?? Border.all(color: MoMoColors.borderSubtle, width: 1.2),
      boxShadow: glow
          ? [
              BoxShadow(
                color: glowColor.withOpacity(0.25),
                blurRadius: 24,
                spreadRadius: 2,
                offset: const Offset(0, 8),
              ),
              BoxShadow(
                color: Colors.black.withOpacity(0.04),
                blurRadius: 6,
                offset: const Offset(0, 2),
              ),
            ]
          : [
              BoxShadow(
                color: const Color(0xFF0F172A).withOpacity(0.06),
                blurRadius: 18,
                spreadRadius: 0,
                offset: const Offset(0, 8),
              ),
              BoxShadow(
                color: const Color(0xFF0F172A).withOpacity(0.03),
                blurRadius: 4,
                spreadRadius: 0,
                offset: const Offset(0, 2),
              ),
            ],
    );
  }

  // 3D Elevated Card with Solid Background & Soft Shadows
  static BoxDecoration threeDCardDecoration({
    Color? baseColor,
    BorderRadius? borderRadius,
    Color? glowColor,
    bool isInteractive = true,
  }) {
    final radius = borderRadius ?? BorderRadius.circular(22);
    return BoxDecoration(
      color: baseColor ?? Colors.white,
      borderRadius: radius,
      border: Border.all(
        color: const Color(0xFFE2EBEF),
        width: 1.2,
      ),
      boxShadow: [
        BoxShadow(
          color: (glowColor ?? const Color(0xFF0F172A)).withOpacity(0.06),
          blurRadius: 18,
          spreadRadius: -2,
          offset: const Offset(0, 8),
        ),
        BoxShadow(
          color: (glowColor ?? const Color(0xFF0F172A)).withOpacity(0.03),
          blurRadius: 4,
          spreadRadius: 0,
          offset: const Offset(0, 2),
        ),
      ],
    );
  }

  // 3D Deep Hero Card with Solid Dark Navy Background
  static BoxDecoration threeDHeroDecoration({
    Color? backgroundColor,
    BorderRadius? borderRadius,
    Color glowColor = MoMoColors.teal,
  }) {
    return BoxDecoration(
      color: backgroundColor ?? MoMoColors.darkNavy,
      borderRadius: borderRadius ?? BorderRadius.circular(24),
      border: Border.all(
        color: glowColor.withOpacity(0.5),
        width: 1.5,
      ),
      boxShadow: [
        BoxShadow(
          color: glowColor.withOpacity(0.22),
          blurRadius: 24,
          spreadRadius: 0,
          offset: const Offset(0, 10),
        ),
        BoxShadow(
          color: Colors.black.withOpacity(0.15),
          blurRadius: 8,
          spreadRadius: 0,
          offset: const Offset(0, 4),
        ),
      ],
    );
  }

  // 3D Tactile Floating Icon Box with Solid Color
  static BoxDecoration threeDIconBoxDecoration({
    required Color color,
    double radius = 14,
  }) {
    return BoxDecoration(
      color: color.withOpacity(0.12),
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(
        color: color.withOpacity(0.45),
        width: 1.2,
      ),
      boxShadow: [
        BoxShadow(
          color: color.withOpacity(0.15),
          blurRadius: 10,
          offset: const Offset(0, 4),
        ),
      ],
    );
  }

  // 3D Tactile Pushable Button Decoration with Solid Color
  static BoxDecoration threeDButtonDecoration({
    required Color baseColor,
    required Color shadowColor,
    double radius = 14,
  }) {
    return BoxDecoration(
      color: baseColor,
      borderRadius: BorderRadius.circular(radius),
      boxShadow: [
        BoxShadow(
          color: shadowColor,
          blurRadius: 0,
          offset: const Offset(0, 4),
        ),
        BoxShadow(
          color: shadowColor.withOpacity(0.25),
          blurRadius: 10,
          offset: const Offset(0, 6),
        ),
      ],
    );
  }

  // Solid MoMo Yellow Wallet Card
  static BoxDecoration get walletCardDecoration => BoxDecoration(
    color: MoMoColors.yellow,
    borderRadius: BorderRadius.circular(22),
    border: Border.all(color: MoMoColors.yellowDark, width: 1.5),
    boxShadow: [
      BoxShadow(
        color: MoMoColors.yellow.withOpacity(0.35),
        blurRadius: 18,
        spreadRadius: 0,
        offset: const Offset(0, 8),
      ),
      BoxShadow(
        color: Colors.black.withOpacity(0.04),
        blurRadius: 4,
        offset: const Offset(0, 2),
      ),
    ],
  );

  static BoxDecoration get creditCardDecoration => BoxDecoration(
    color: Colors.white,
    borderRadius: BorderRadius.circular(22),
    border: Border.all(color: MoMoColors.teal.withOpacity(0.4), width: 1.5),
    boxShadow: [
      BoxShadow(
        color: MoMoColors.teal.withOpacity(0.12),
        blurRadius: 16,
        offset: const Offset(0, 6),
      ),
    ],
  );

  static BoxDecoration gradientBadge(List<Color> colors) {
    final solidColor = colors.isNotEmpty ? colors.first : MoMoColors.teal;
    return BoxDecoration(
      color: solidColor,
      borderRadius: BorderRadius.circular(30),
      boxShadow: [
        BoxShadow(
          color: solidColor.withOpacity(0.30),
          blurRadius: 8,
          offset: const Offset(0, 3),
        ),
      ],
    );
  }
}
