import 'dart:ui';
import 'package:flutter/material.dart';
import '../theme/momo_theme.dart';

class ThreeDGlassCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final double borderRadius;
  final Color? glowColor;
  final bool isDark;
  final VoidCallback? onTap;
  final double? width;
  final double? height;

  const ThreeDGlassCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(18),
    this.margin,
    this.borderRadius = 22,
    this.glowColor,
    this.isDark = false,
    this.onTap,
    this.width,
    this.height,
  });

  @override
  Widget build(BuildContext context) {
    final effectiveGlow = glowColor ?? (isDark ? MoMoColors.teal : const Color(0xFF0F172A));

    Widget content = Container(
      width: width,
      height: height,
      margin: margin,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(borderRadius),
        boxShadow: [
          // 1. Ambient Volumetric Glow
          BoxShadow(
            color: effectiveGlow.withOpacity(isDark ? 0.28 : 0.08),
            blurRadius: 24,
            spreadRadius: -2,
            offset: const Offset(0, 10),
          ),
          // 2. Contact Occlusion Shadow
          BoxShadow(
            color: Colors.black.withOpacity(isDark ? 0.35 : 0.04),
            blurRadius: 6,
            spreadRadius: 0,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(borderRadius),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
          child: Container(
            padding: padding,
            decoration: BoxDecoration(
              color: isDark
                  ? MoMoColors.darkNavy.withOpacity(0.94)
                  : Colors.white.withOpacity(0.92),
              borderRadius: BorderRadius.circular(borderRadius),
              border: Border.all(
                color: isDark
                    ? (glowColor ?? MoMoColors.teal).withOpacity(0.40)
                    : const Color(0xFFE2EBEF),
                width: 1.5,
              ),
            ),
            child: child,
          ),
        ),
      ),
    );

    if (onTap != null) {
      return GestureDetector(
        onTap: onTap,
        child: content,
      );
    }

    return content;
  }
}
