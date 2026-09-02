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
              gradient: LinearGradient(
                colors: isDark
                    ? [
                        const Color(0xFF06212D).withOpacity(0.92),
                        const Color(0xFF0B3347).withOpacity(0.85),
                        const Color(0xFF041B26).withOpacity(0.95),
                      ]
                    : [
                        Colors.white.withOpacity(0.90),
                        const Color(0xFFF8FAFC).withOpacity(0.75),
                      ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(borderRadius),
              border: Border.all(
                color: isDark
                    ? (glowColor ?? MoMoColors.teal).withOpacity(0.40)
                    : Colors.white.withOpacity(0.85),
                width: 1.5,
              ),
            ),
            child: Stack(
              children: [
                // Top Specular Shine Line for 3D glassy reflection
                Positioned(
                  top: 0,
                  left: 12,
                  right: 12,
                  height: 1.5,
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          Colors.transparent,
                          (isDark ? (glowColor ?? MoMoColors.tealAccent) : Colors.white).withOpacity(0.6),
                          Colors.transparent,
                        ],
                      ),
                    ),
                  ),
                ),
                child,
              ],
            ),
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
