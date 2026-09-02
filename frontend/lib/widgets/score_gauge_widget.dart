import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../models/credit_score_model.dart';
import '../theme/momo_theme.dart';

class ScoreGaugeWidget extends StatefulWidget {
  final int score;
  final CreditTier tier;
  final int? pointsToNext;
  final double? progressToNext;
  final bool isSimulated;
  final VoidCallback? onInfoTap;

  const ScoreGaugeWidget({
    super.key,
    required this.score,
    required this.tier,
    this.pointsToNext,
    this.progressToNext,
    this.isSimulated = false,
    this.onInfoTap,
  });

  @override
  State<ScoreGaugeWidget> createState() => _ScoreGaugeWidgetState();
}

class _ScoreGaugeWidgetState extends State<ScoreGaugeWidget> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scoreAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );
    _scoreAnimation = Tween<double>(begin: 0.0, end: widget.score.toDouble()).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic),
    );
    _controller.forward();
  }

  @override
  void didUpdateWidget(ScoreGaugeWidget oldWidget) {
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
    return AnimatedBuilder(
      animation: _scoreAnimation,
      builder: (context, child) {
        final currentAnimatedScore = _scoreAnimation.value.toInt();
        final animatedTier = CreditTier.fromScore(currentAnimatedScore);

        return SizedBox(
          width: 300,
          height: 220,
          child: Stack(
            alignment: Alignment.center,
            children: [
              // Gauge Canvas
              Positioned(
                top: 0,
                child: CustomPaint(
                  size: const Size(280, 185),
                  painter: _CreditGaugePainter(
                    score: _scoreAnimation.value,
                    maxScore: 1000,
                    tierColor: animatedTier.primaryColor,
                  ),
                ),
              ),

              // Center Content: Score Number, Tier & Status
              Positioned(
                top: widget.isSimulated ? 42 : 54,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (widget.isSimulated)
                      Container(
                        margin: const EdgeInsets.only(bottom: 2),
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: MoMoColors.yellow.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: MoMoColors.yellow.withOpacity(0.5)),
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.auto_awesome, size: 11, color: MoMoColors.yellow),
                            SizedBox(width: 4),
                            Text(
                              'SIMULATED',
                              style: TextStyle(
                                color: MoMoColors.yellow,
                                fontSize: 9,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 0.8,
                              ),
                            ),
                          ],
                        ),
                      ),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: [
                        Text(
                          '$currentAnimatedScore',
                          style: TextStyle(
                            fontSize: 44,
                            fontWeight: FontWeight.w900,
                            color: MoMoColors.textPrimary,
                            letterSpacing: -1,
                            shadows: [
                              Shadow(
                                color: animatedTier.primaryColor.withOpacity(0.6),
                                blurRadius: 18,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 4),
                        const Text(
                          '/1000',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: MoMoColors.textMuted,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    // Tier Badge Pill
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                      decoration: BoxDecoration(
                        color: animatedTier.primaryColor.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: animatedTier.primaryColor.withOpacity(0.8),
                          width: 1.5,
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            _getTierIcon(animatedTier.type),
                            size: 13,
                            color: animatedTier.primaryColor,
                          ),
                          const SizedBox(width: 5),
                          Text(
                            '${animatedTier.name.toUpperCase()} TIER',
                            style: TextStyle(
                              color: animatedTier.primaryColor,
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.6,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              // Bottom Progress to next tier
              Positioned(
                bottom: 4,
                child: () {
                  final int pts = widget.pointsToNext ?? (widget.tier.nextTier != null ? (widget.tier.nextTier!.minScore - widget.score).clamp(0, 1000) : 0);
                  if (pts > 0) {
                    return Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.arrow_circle_up_rounded,
                          size: 15,
                          color: widget.tier.nextTier?.primaryColor ?? MoMoColors.yellow,
                        ),
                        const SizedBox(width: 5),
                        Text(
                          '$pts pts to reach ${widget.tier.nextTier?.name}',
                          style: TextStyle(
                            color: widget.tier.nextTier?.primaryColor ?? MoMoColors.textSecondary,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    );
                  }
                  return const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.military_tech_rounded, size: 15, color: MoMoColors.platinum),
                      SizedBox(width: 4),
                      Text(
                        'Highest MoMo Credit Tier Achieved',
                        style: TextStyle(
                          color: MoMoColors.platinum,
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  );
                }(),
              ),
            ],
          ),
        );
      },
    );
  }

  IconData _getTierIcon(TierType type) {
    switch (type) {
      case TierType.start:
        return Icons.shield_outlined;
      case TierType.grow:
        return Icons.trending_up_rounded;
      case TierType.thrive:
        return Icons.bolt_rounded;
      case TierType.prime:
        return Icons.diamond_rounded;
    }
  }
}

class _CreditGaugePainter extends CustomPainter {
  final double score;
  final double maxScore;
  final Color tierColor;

  _CreditGaugePainter({
    required this.score,
    required this.maxScore,
    required this.tierColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height * 0.75);
    final radius = size.width * 0.42;

    const startAngle = math.pi * 0.85; // ~153 degrees
    const totalSweepAngle = math.pi * 1.30; // ~234 degrees
    const strokeWidth = 14.0;

    final backgroundArcPaint = Paint()
      ..color = MoMoColors.cardNavy.withOpacity(0.9)
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    final baseTrackPaint = Paint()
      ..color = const Color(0xFF1B3860)
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    // Draw background track
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      startAngle,
      totalSweepAngle,
      false,
      backgroundArcPaint,
    );

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      startAngle,
      totalSweepAngle,
      false,
      baseTrackPaint,
    );

    // Active progress arc
    final progressFraction = (score / maxScore).clamp(0.0, 1.0);
    final activeSweepAngle = totalSweepAngle * progressFraction;

    if (activeSweepAngle > 0.01) {
      // 3D Shadow under arc
      final shadowArcPaint = Paint()
        ..color = Colors.black.withOpacity(0.3)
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
            MoMoColors.tier1Start,
            MoMoColors.tier2Grow,
            MoMoColors.tier3Thrive,
            MoMoColors.tier4Prime,
          ],
          stops: const [0.0, 0.35, 0.70, 1.0],
          transform: GradientRotation(startAngle - math.pi * 0.85),
        ).createShader(Rect.fromCircle(center: center, radius: radius))
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth + 1.0
        ..strokeCap = StrokeCap.round;

      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        startAngle,
        activeSweepAngle,
        false,
        activeArcPaint,
      );

      // Specular highlight on top half of arc for 3D glass sheen
      final specularPaint = Paint()
        ..color = Colors.white.withOpacity(0.40)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5
        ..strokeCap = StrokeCap.round;

      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius - 2.5),
        startAngle,
        activeSweepAngle,
        false,
        specularPaint,
      );

      // Glowing dot at the tip
      final currentAngle = startAngle + activeSweepAngle;
      final tipX = center.dx + radius * math.cos(currentAngle);
      final tipY = center.dy + radius * math.sin(currentAngle);

      final glowPaint = Paint()
        ..color = tierColor.withOpacity(0.5)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10);
      canvas.drawCircle(Offset(tipX, tipY), 9, glowPaint);

      final dotPaint = Paint()..color = Colors.white;
      canvas.drawCircle(Offset(tipX, tipY), 5.5, dotPaint);
    }

    // Draw Tier markers along the arc
    _drawTierTicks(canvas, center, radius, startAngle, totalSweepAngle);
  }

  void _drawTierTicks(Canvas canvas, Offset center, double radius, double startAngle, double totalAngle) {
    final tickPaint = Paint()
      ..color = Colors.white.withOpacity(0.3)
      ..strokeWidth = 1.5;

    final thresholds = [0.40, 0.65, 0.85]; // Silver, Gold, Platinum boundaries

    for (final fraction in thresholds) {
      final angle = startAngle + totalAngle * fraction;
      final innerRadius = radius - 10;
      final outerRadius = radius + 10;

      final p1 = Offset(
        center.dx + innerRadius * math.cos(angle),
        center.dy + innerRadius * math.sin(angle),
      );
      final p2 = Offset(
        center.dx + outerRadius * math.cos(angle),
        center.dy + outerRadius * math.sin(angle),
      );

      canvas.drawLine(p1, p2, tickPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _CreditGaugePainter oldDelegate) {
    return oldDelegate.score != score || oldDelegate.tierColor != tierColor;
  }
}
