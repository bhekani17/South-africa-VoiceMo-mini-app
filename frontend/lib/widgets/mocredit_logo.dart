import 'package:flutter/material.dart';
import '../theme/momo_theme.dart';

class MoCreditLogo extends StatelessWidget {
  final double size;
  final bool showWordmark;
  final bool showTagline;
  final bool isDark; // true for white background, false for dark background
  final String? customTagline;

  const MoCreditLogo({
    super.key,
    this.size = 32,
    this.showWordmark = true,
    this.showTagline = false,
    this.isDark = true,
    this.customTagline,
  });

  @override
  Widget build(BuildContext context) {
    final moColor = isDark ? MoMoColors.teal : Colors.white;
    final creditColor = MoMoColors.yellow;
    final taglineColor = isDark ? MoMoColors.textSecondary : Colors.white70;

    Widget mark = SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _MoCreditLogoPainter(),
      ),
    );

    if (!showWordmark) {
      return mark;
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            mark,
            SizedBox(width: size * 0.28),
            RichText(
              text: TextSpan(
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontSize: size * 0.75,
                  fontWeight: FontWeight.w900,
                  letterSpacing: -0.5,
                ),
                children: [
                  TextSpan(
                    text: 'Mo',
                    style: TextStyle(color: moColor),
                  ),
                  TextSpan(
                    text: 'Credit',
                    style: TextStyle(color: creditColor),
                  ),
                ],
              ),
            ),
          ],
        ),
        if (showTagline) ...[
          SizedBox(height: size * 0.12),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(width: 14, height: 1.5, color: MoMoColors.teal),
              const SizedBox(width: 6),
              Text(
                (customTagline ?? 'BUILD HEALTH. UNLOCK MORE.').toUpperCase(),
                style: TextStyle(
                  fontSize: size * 0.28,
                  fontWeight: FontWeight.w800,
                  color: taglineColor,
                  letterSpacing: 1.2,
                ),
              ),
              const SizedBox(width: 6),
              Container(width: 14, height: 1.5, color: MoMoColors.teal),
            ],
          ),
        ],
      ],
    );
  }
}

class _MoCreditLogoPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Teal Path (Left "M" leg & inner check junction)
    final tealPaint = Paint()
      ..color = const Color(0xFF008B8F)
      ..style = PaintingStyle.fill;

    // Yellow / Gold Paint (Check base & 3 rising growth bars)
    final yellowPaint = Paint()
      ..color = const Color(0xFFFFD100)
      ..style = PaintingStyle.fill;

    // 1. Left Teal Diagonal Stem (The 'M' anchor)
    final tealPath = Path();
    tealPath.moveTo(w * 0.08, h * 0.40);
    tealPath.lineTo(w * 0.30, h * 0.40);
    tealPath.lineTo(w * 0.30, h * 0.65);
    tealPath.lineTo(w * 0.42, h * 0.52);
    tealPath.lineTo(w * 0.30, h * 0.85);
    tealPath.lineTo(w * 0.08, h * 0.85);
    tealPath.close();

    // Rounding & drawing left teal pill stem
    final rTeal = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.06, h * 0.38, w * 0.24, h * 0.54),
      Radius.circular(w * 0.10),
    );
    canvas.drawRRect(rTeal, tealPaint);

    // Diagonal connector from teal to yellow
    final connectPath = Path();
    connectPath.moveTo(w * 0.18, h * 0.80);
    connectPath.lineTo(w * 0.46, h * 0.86);
    connectPath.lineTo(w * 0.62, h * 0.62);
    connectPath.lineTo(w * 0.50, h * 0.54);
    connectPath.close();
    canvas.drawPath(connectPath, yellowPaint);

    // 2. Three Ascending Growth Bars (Yellow #FFD100)
    // Bar 1 (Shortest)
    final bar1 = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.44, h * 0.40, w * 0.15, h * 0.28),
      Radius.circular(w * 0.075),
    );
    canvas.drawRRect(bar1, yellowPaint);

    // Bar 2 (Medium)
    final bar2 = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.63, h * 0.22, w * 0.15, h * 0.48),
      Radius.circular(w * 0.075),
    );
    canvas.drawRRect(bar2, yellowPaint);

    // Bar 3 (Tallest)
    final bar3 = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.82, h * 0.04, w * 0.15, h * 0.68),
      Radius.circular(w * 0.075),
    );
    canvas.drawRRect(bar3, yellowPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
