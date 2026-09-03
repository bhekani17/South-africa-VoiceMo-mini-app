import 'package:flutter/material.dart';
import 'dart:math' as math;
import '../theme/momo_theme.dart';
import '../models/credit_score_model.dart';
import '../state/app_state.dart';
import 'score_simulator_sheet.dart';

class ClearScoreCircleHero extends StatelessWidget {
  const ClearScoreCircleHero({super.key});

  @override
  Widget build(BuildContext context) {
    final appState = AppScope.of(context);
    final finalScore = appState.calculatedScore;
    
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: finalScore.toDouble()),
      duration: const Duration(milliseconds: 1500),
      curve: Curves.easeOutCubic,
      builder: (context, animatedScore, child) {
        final score = animatedScore.toInt();
        final tier = CreditTier.fromScore(score);
        final pointsToNext = tier.nextTier != null ? (tier.nextTier!.minScore - score) : 0;
        
        return GestureDetector(
      onTap: () {
        showModalBottomSheet(
          context: context,
          isScrollControlled: true,
          backgroundColor: Colors.transparent,
          builder: (context) => const ScoreSimulatorSheet(),
        );
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: MoMoColors.borderSubtle),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 16,
              offset: const Offset(0, 4),
            )
          ],
        ),
        child: Column(
          children: [
            // Top Bar: Credit Health Label & Simulator Icon
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: tier.primaryColor.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        _getTierRatingLabel(tier.type),
                        style: TextStyle(
                          color: tier.primaryColor,
                          fontSize: 11,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ),
                  ],
                ),
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: MoMoColors.surfaceLight,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.speed_rounded, color: MoMoColors.textSecondary, size: 20),
                )
              ],
            ),
            const SizedBox(height: 24),

            // Huge Score Circle Gauge
            SizedBox(
              height: 230,
              width: 250,
              child: Stack(
                children: [
                  // The Custom Arc Painter
                  Positioned.fill(
                    child: CustomPaint(
                      painter: _HugeClearScoreGaugePainter(
                        score: score.toDouble(),
                        maxScore: 1000.0,
                        tierColor: tier.primaryColor,
                      ),
                    ),
                  ),

                  // Center Text Content
                  Align(
                    alignment: const Alignment(0, 0.15),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text(
                          'MoMo Trust Score',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: MoMoColors.textSecondary,
                            letterSpacing: -0.2,
                          ),
                        ),
                        Text(
                          score.toString(),
                          style: TextStyle(
                            fontSize: 64,
                            fontWeight: FontWeight.w900,
                            color: MoMoColors.textPrimary,
                            height: 1.1,
                            letterSpacing: -2.0,
                            shadows: [
                              Shadow(
                                color: tier.primaryColor.withOpacity(0.15),
                                blurRadius: 20,
                                offset: const Offset(0, 4),
                              )
                            ],
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                          margin: const EdgeInsets.only(top: 2),
                          decoration: BoxDecoration(
                            color: MoMoColors.success.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.trending_up_rounded, color: MoMoColors.success, size: 14),
                              SizedBox(width: 4),
                              Text(
                                'Good Standing',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w800,
                                  color: MoMoColors.success,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            
            // Tier Upgrade Next Step logic
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                color: tier.nextTier?.primaryColor.withOpacity(0.08) ?? MoMoColors.yellow.withOpacity(0.08),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: tier.nextTier?.primaryColor.withOpacity(0.2) ?? MoMoColors.yellow.withOpacity(0.2),
                ),
              ),
              child: Row(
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
                        'Maximum Platinum Score Achieved',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                          color: MoMoColors.textPrimary,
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
                            color: MoMoColors.textPrimary,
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
      },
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

    const startAngle = math.pi * 0.75; 
    const totalSweepAngle = math.pi * 1.50; 
    const strokeWidth = 16.0;

    // 1. Background Track Arc (Light Grey for Light Theme)
    final backgroundArcPaint = Paint()
      ..color = MoMoColors.surfaceLight
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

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
      final activeArcPaint = Paint()
        ..shader = SweepGradient(
          startAngle: startAngle,
          endAngle: startAngle + totalSweepAngle,
          colors: const [
            Color(0xFFD97706), // Bronze
            Color(0xFF94A3B8), // Silver
            Color(0xFFF59E0B), // Gold
            Color(0xFF06B6D4), // Platinum
          ],
          stops: const [0.0, 0.35, 0.70, 1.0],
          transform: GradientRotation(startAngle - math.pi * 0.75),
        ).createShader(Rect.fromCircle(center: center, radius: radius))
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.round;

      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        startAngle,
        activeSweepAngle,
        false,
        activeArcPaint,
      );

      // 3. Glowing Tip Needle Dot at circumference
      final currentAngle = startAngle + activeSweepAngle;
      final needleCenter = Offset(
        center.dx + radius * math.cos(currentAngle),
        center.dy + radius * math.sin(currentAngle),
      );

      final needleGlowPaint = Paint()
        ..color = tierColor.withOpacity(0.4)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8);
      canvas.drawCircle(needleCenter, 12, needleGlowPaint);

      final needlePaint = Paint()..color = Colors.white;
      canvas.drawCircle(needleCenter, 8, needlePaint);

      final needleInnerPaint = Paint()..color = tierColor;
      canvas.drawCircle(needleCenter, 5, needleInnerPaint);
    }

    // 4. Subtle Tick markers at 0, 400, 600, 800, 1000
    _drawTick(canvas, center, radius, startAngle, '0');
    _drawTick(canvas, center, radius, startAngle + totalSweepAngle * 0.40, '400');
    _drawTick(canvas, center, radius, startAngle + totalSweepAngle * 0.60, '600');
    _drawTick(canvas, center, radius, startAngle + totalSweepAngle * 0.80, '800');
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
      ..color = MoMoColors.textMuted.withOpacity(0.5)
      ..strokeWidth = 2.0;
    canvas.drawLine(inner, outer, tickPaint);
  }

  @override
  bool shouldRepaint(covariant _HugeClearScoreGaugePainter oldDelegate) {
    return oldDelegate.score != score || oldDelegate.tierColor != tierColor;
  }
}
