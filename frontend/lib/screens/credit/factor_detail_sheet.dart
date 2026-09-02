import 'package:flutter/material.dart';
import '../../models/credit_score_model.dart';
import '../../theme/momo_theme.dart';

class FactorDetailSheet extends StatelessWidget {
  final ScoreFactor factor;

  const FactorDetailSheet({super.key, required this.factor});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 20,
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      decoration: const BoxDecoration(
        color: MoMoColors.cardNavy,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: MoMoColors.yellow.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(factor.icon, color: MoMoColors.yellow, size: 24),
                  ),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        factor.title,
                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w900, color: MoMoColors.textPrimary),
                      ),
                      Text(
                        'Weight: ${factor.weightPercentage.toStringAsFixed(0)}% of total score',
                        style: const TextStyle(fontSize: 11, color: MoMoColors.textSecondary),
                      ),
                    ],
                  ),
                ],
              ),
              IconButton(
                icon: const Icon(Icons.close_rounded, color: MoMoColors.textSecondary),
                onPressed: () => Navigator.pop(context),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Rating score progress
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: MoMoColors.surfaceLight,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Factor Rating', style: TextStyle(color: MoMoColors.textSecondary, fontSize: 12)),
                    Text(
                      '${(factor.ratingScore * 100).toStringAsFixed(0)}% • ${factor.statusLabel}',
                      style: TextStyle(
                        color: factor.impactColor,
                        fontWeight: FontWeight.w800,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: factor.ratingScore,
                    backgroundColor: MoMoColors.cardNavy,
                    valueColor: AlwaysStoppedAnimation<Color>(factor.impactColor),
                    minHeight: 8,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Summary & Why it matters
          const Text('Why This Factor Matters', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: MoMoColors.textPrimary)),
          const SizedBox(height: 4),
          Text(
            factor.whyItMatters,
            style: const TextStyle(fontSize: 12, color: MoMoColors.textSecondary, height: 1.4),
          ),
          const SizedBox(height: 14),

          // Telemetry Signals
          const Text('Behavioral Signals', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: MoMoColors.textPrimary)),
          const SizedBox(height: 8),
          ...factor.details.map((detail) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Row(
                children: [
                  const Icon(Icons.check_circle_outline_rounded, size: 14, color: MoMoColors.yellow),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      detail,
                      style: const TextStyle(fontSize: 12, color: MoMoColors.textPrimary),
                    ),
                  ),
                ],
              ),
            );
          }),
          const SizedBox(height: 14),

          // Actionable coaching tip
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: MoMoColors.yellow.withOpacity(0.12),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: MoMoColors.yellow.withOpacity(0.4)),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.lightbulb_outline_rounded, color: MoMoColors.yellow, size: 18),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Pro-Tip to Boost Score:',
                        style: TextStyle(color: MoMoColors.yellow, fontWeight: FontWeight.w800, fontSize: 11),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        factor.actionableTip,
                        style: const TextStyle(color: MoMoColors.textPrimary, fontSize: 11, height: 1.3),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}
