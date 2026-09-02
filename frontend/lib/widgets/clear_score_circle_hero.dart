import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../models/credit_score_model.dart';
import '../theme/momo_theme.dart';

class ClearScoreCircleHero extends StatefulWidget {
  final int score;
  final CreditTier tier;
  final int scoreBoost;
  final VoidCallback? onTap;

  const ClearScoreCircleHero({
    super.key,
    required this.score,
    required this.tier,
    this.scoreBoost = 0,
    this.onTap,
  });

  @override
  State<ClearScoreCircleHero> createState() => _ClearScoreCircleHeroState();
}

class _ClearScoreCircleHeroState extends State<ClearScoreCircleHero> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scoreAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    );
    _scoreAnimation = Tween<double>(begin: 0.0, end: widget.score.toDouble()).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic),
    );
    _controller.forward();
  }

  @override
  void didUpdateWidget(ClearScoreCircleHero oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.score != widget.score) {
      _scoreAnimation = Tween<double>(
        begin: _scoreAnimation.value,
        end: widget.score.toDouble(),
      ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic));
      _controller
        ..reset()
        ..forward();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tier = widget.tier;
    final int pointsToNext = tier.nextTier != null ? (tier.nextTier!.minScore - widget.score).clamp(0, 1000) : 0;

    return GestureDetector(
      onTap: widget.onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 22, horizontal: 16),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              const Color(0xFF142B4C),
              const Color(0xFF0C1B30),
            ],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: tier.primaryColor.withOpacity(0.35), width: 1.2),
          boxShadow: [
            BoxShadow(
              color: tier.primaryColor.withOpacity(0.12),
              blurRadius: 28,
              spreadRadius: 2,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Column(
          children: [
            // Top Header: Label & Live Badge
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: MoMoColors.yellow.withOpacity(0.15),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.speed_rounded, color: MoMoColors.yellow, size: 16),
                      ),
                      const SizedBox(width: 8),
                      const Flexible(
                        child: Text(
                          'CREDIT HEALTH SCORE',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                            color: MoMoColors.textSecondary,
                            letterSpacing: 0.8,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: tier.primaryColor.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: tier.primaryColor.withOpacity(0.5)),
                  ),
                  child: Text(
                    '${tier.name.toUpperCase()} TIER',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w900,
                      color: tier.primaryColor,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Huge ClearScore Circular Dial
            AnimatedBuilder(
              animation: _scoreAnimation,
              builder: (context, child) {
                final currentAnimatedScore = _scoreAnimation.value.toInt();

                return SizedBox(
                  width: 250,
                  height: 230,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      // Ambient Radial Glow
                      Positioned(
                        top: 20,
                        child: Container(
                          width: 170,
                          height: 170,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: tier.primaryColor.withOpacity(0.22),
                                blurRadius: 45,
                                spreadRadius: 10,
                              ),
                            ],
                          ),
                        ),
                      ),

                      // Custom Arc Painter
                      CustomPaint(
                        size: const Size(240, 220),
                        painter: _HugeClearScoreGaugePainter(
                          score: _scoreAnimation.value,
                          maxScore: 1000,
                          tierColor: tier.primaryColor,
                        ),
                      ),

                      // Center Score Information
                      Positioned(
                        top: 52,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (widget.scoreBoost > 0)
                              Container(
                                margin: const EdgeInsets.only(bottom: 4),
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                decoration: BoxDecoration(
                                  color: MoMoColors.success.withOpacity(0.2),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Text(
                                  '+${widget.scoreBoost} pts Boosted',
                                  style: const TextStyle(
                                    color: MoMoColors.success,
                                    fontSize: 10,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                            // Big Score Number
                            Text(
                              '$currentAnimatedScore',
                              style: TextStyle(
                                fontSize: 52,
                                fontWeight: FontWeight.w900,
                                color: MoMoColors.textPrimary,
                                letterSpacing: -2,
                                height: 1.0,
                                shadows: [
                                  Shadow(
                                    color: tier.primaryColor.withOpacity(0.7),
                                    blurRadius: 20,
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 2),
                            const Text(
                              'OUT OF 1000',
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                color: MoMoColors.textMuted,
                                letterSpacing: 1.2,
                              ),
                            ),
                            const SizedBox(height: 8),
                            // Score Rating Pill (e.g. Excellent / Very Good)
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                              decoration: BoxDecoration(
                                color: tier.primaryColor.withOpacity(0.18),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: tier.primaryColor.withOpacity(0.4)),
                              ),
                              child: Text(
                                _getTierRatingLabel(tier.type),
                                style: TextStyle(
                                  color: tier.primaryColor,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 0.5,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),

            // Next Tier / Progress Indicator
            Container(
              margin: const EdgeInsets.only(top: 4),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: MoMoColors.surfaceLight.withOpacity(0.6),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: MoMoColors.borderSubtle),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (pointsToNext > 0) ...[
                    Icon(Icons.arrow_circle_up_rounded, size: 16, color: tier.nextTier?.primaryColor ?? MoMoColors.yellow),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        '$pointsToNext pts to reach ${tier.nextTier?.name} Tier',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: tier.nextTier?.primaryColor ?? MoMoColors.yellow,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ] else ...[
                    const Icon(Icons.star_rounded, size: 16, color: MoMoColors.platinum),
                    const SizedBox(width: 6),
                    const Flexible(
                      child: Text(
                        'Maximum Platinum Score Tier Achieved',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                          color: MoMoColors.platinum,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 14),

            const Divider(color: MoMoColors.borderSubtle, height: 1),
            const SizedBox(height: 12),

            // Bottom Action Bar: View Full Report & Factors
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Expanded(
                  child: Row(
                    children: [
                      Icon(Icons.auto_awesome, size: 14, color: MoMoColors.yellow),
                      SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          'Explore 6 Factors & Boosters',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: MoMoColors.yellow,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  'View Analysis >',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    color: tier.primaryColor,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  String _getTierRatingLabel(TierType type) {
    switch (type) {
      case TierType.start:
        return 'TIER 1 • START';
      case TierType.grow:
        return 'TIER 2 • GROW';
      case TierType.thrive:
        return 'TIER 3 • THRIVE';
      case TierType.prime:
        return 'TIER 4 • PRIME';
    }
  }
}

class _HugeClearScoreGaugePainter extends CustomPainter {
  final double score;
  final double maxScore;
  final Color tierColor;

  _HugeClearScoreGaugePainter({
    required this.score,
    required this.maxScore,
    required this.tierColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height * 0.52);
    final radius = size.width * 0.44;

    const startAngle = math.pi * 0.75; // 135 degrees
    const totalSweepAngle = math.pi * 1.50; // 270 degrees full gauge sweep
    const strokeWidth = 16.0;

    // 1. Background Track Arc (Darker Navy)
    final backgroundArcPaint = Paint()
      ..color = const Color(0xFF0F2238)
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    final trackBorderPaint = Paint()
      ..color = const Color(0xFF1E3A5F).withOpacity(0.5)
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth + 2.0
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      startAngle,
      totalSweepAngle,
      false,
      trackBorderPaint,
    );

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      startAngle,
      totalSweepAngle,
      false,
      backgroundArcPaint,
    );

    // 2. Active Gradient Colored Arc
    final progressFraction = (score / maxScore).clamp(0.0, 1.0);
    final activeSweepAngle = totalSweepAngle * progressFraction;

    if (activeSweepAngle > 0.01) {
      // 3D Occlusion shadow under arc
      final shadowArcPaint = Paint()
        ..color = Colors.black.withOpacity(0.4)
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth + 4.0
        ..strokeCap = StrokeCap.round
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6);

      canvas.drawArc(
        Rect.fromCircle(center: Offset(center.dx, center.dy + 3), radius: radius),
        startAngle,
        activeSweepAngle,
        false,
        shadowArcPaint,
      );

      final activeArcPaint = Paint()
        ..shader = SweepGradient(
          startAngle: startAngle,
          endAngle: startAngle + totalSweepAngle,
          colors: const [
            Color(0xFF008B8F), // Tier 1: START (Teal)
            Color(0xFF0284C7), // Tier 2: GROW (Sky Blue)
            Color(0xFFFFD100), // Tier 3: THRIVE (MTN Yellow)
            Color(0xFF8B5CF6), // Tier 4: PRIME (Violet)
          ],
          stops: const [0.0, 0.35, 0.70, 1.0],
          transform: GradientRotation(startAngle - math.pi * 0.75),
        ).createShader(Rect.fromCircle(center: center, radius: radius))
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.round;

      // Volumetric glow backdrop for active progress
      final glowPaint = Paint()
        ..color = tierColor.withOpacity(0.40)
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth + 6.0
        ..strokeCap = StrokeCap.round
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 12);

      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        startAngle,
        activeSweepAngle,
        false,
        glowPaint,
      );

      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        startAngle,
        activeSweepAngle,
        false,
        activeArcPaint,
      );

      // Specular highlight on top half of arc for 3D tubular glass reflection
      final specularPaint = Paint()
        ..color = Colors.white.withOpacity(0.45)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5
        ..strokeCap = StrokeCap.round;

      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius - (strokeWidth * 0.25)),
        startAngle,
        activeSweepAngle,
        false,
        specularPaint,
      );

      // 3. Glowing 3D Spherical Needle at circumference
      final currentAngle = startAngle + activeSweepAngle;
      final needleCenter = Offset(
        center.dx + radius * math.cos(currentAngle),
        center.dy + radius * math.sin(currentAngle),
      );

      // Outer glow circle
      final needleGlowPaint = Paint()
        ..color = tierColor.withOpacity(0.6)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8);
      canvas.drawCircle(needleCenter, 12, needleGlowPaint);

      // White/Yellow Needle Center Dot
      final needlePaint = Paint()..color = Colors.white;
      canvas.drawCircle(needleCenter, 7, needlePaint);

      final needleInnerPaint = Paint()..color = tierColor;
      canvas.drawCircle(needleCenter, 4, needleInnerPaint);
    }

    // 4. Subtle Tick markers at 0, 400, 650, 850, 1000
    _drawTick(canvas, center, radius, startAngle, '0');
    _drawTick(canvas, center, radius, startAngle + totalSweepAngle * 0.40, '400');
    _drawTick(canvas, center, radius, startAngle + totalSweepAngle * 0.65, '650');
    _drawTick(canvas, center, radius, startAngle + totalSweepAngle * 0.85, '850');
    _drawTick(canvas, center, radius, startAngle + totalSweepAngle, '1000');
  }

  void _drawTick(Canvas canvas, Offset center, double radius, double angle, String label) {
    final inner = Offset(
      center.dx + (radius - 14) * math.cos(angle),
      center.dy + (radius - 14) * math.sin(angle),
    );
    final outer = Offset(
      center.dx + (radius - 9) * math.cos(angle),
      center.dy + (radius - 9) * math.sin(angle),
    );

    final tickPaint = Paint()
      ..color = MoMoColors.textMuted.withOpacity(0.4)
      ..strokeWidth = 1.5;
    canvas.drawLine(inner, outer, tickPaint);
  }

  @override
  bool shouldRepaint(covariant _HugeClearScoreGaugePainter oldDelegate) {
    return oldDelegate.score != score || oldDelegate.tierColor != tierColor;
  }
}
