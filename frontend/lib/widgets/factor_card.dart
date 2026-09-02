import 'package:flutter/material.dart';
import '../models/credit_score_model.dart';
import '../theme/momo_theme.dart';

class FactorCard extends StatelessWidget {
  final ScoreFactor factor;
  final VoidCallback onTap;

  const FactorCard({
    super.key,
    required this.factor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final bool isPositive = factor.impact == FactorImpact.positive;
    final bool isNegative = factor.impact == FactorImpact.negative;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        splashColor: MoMoColors.yellow.withOpacity(0.1),
        highlightColor: Colors.white.withOpacity(0.04),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: MoMoTheme.cardDecoration(
            color: MoMoColors.cardNavy,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header Row: Icon + Title + Weight Badge + Impact Pill
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: factor.impactColor.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(factor.icon, color: factor.impactColor, size: 20),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Wrap(
                          crossAxisAlignment: WrapCrossAlignment.center,
                          spacing: 6,
                          runSpacing: 2,
                          children: [
                            Text(
                              factor.title,
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                                color: MoMoColors.textPrimary,
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(
                                color: MoMoColors.surfaceLight,
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                '${factor.weightPercentage.toInt()}% Weight',
                                style: const TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w600,
                                  color: MoMoColors.textSecondary,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 2),
                        Text(
                          factor.statusLabel,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: factor.impactColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                  // Helping / Hurting badge
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: isPositive
                          ? MoMoColors.success.withOpacity(0.15)
                          : isNegative
                              ? MoMoColors.danger.withOpacity(0.15)
                              : MoMoColors.warning.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: factor.impactColor.withOpacity(0.3),
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          isPositive
                              ? Icons.trending_up_rounded
                              : isNegative
                                  ? Icons.trending_down_rounded
                                  : Icons.remove_rounded,
                          size: 13,
                          color: factor.impactColor,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          isPositive
                              ? 'Helping'
                              : isNegative
                                  ? 'Hurting'
                                  : 'Neutral',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: factor.impactColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 12),

              // Summary Text
              Text(
                factor.summary,
                style: const TextStyle(
                  fontSize: 13,
                  color: MoMoColors.textSecondary,
                  height: 1.35,
                ),
              ),

              const SizedBox(height: 12),

              // Rating Progress Bar
              Row(
                children: [
                  Expanded(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: LinearProgressIndicator(
                        value: factor.ratingScore,
                        backgroundColor: MoMoColors.surfaceLight,
                        valueColor: AlwaysStoppedAnimation<Color>(factor.impactColor),
                        minHeight: 6,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  const Icon(Icons.arrow_forward_ios_rounded, size: 12, color: MoMoColors.textMuted),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
