import 'package:flutter/material.dart';
import '../models/credit_score_model.dart';
import '../theme/momo_theme.dart';

class TierBadge extends StatelessWidget {
  final CreditTier tier;
  final bool showDescription;
  final bool isCompact;

  const TierBadge({
    super.key,
    required this.tier,
    this.showDescription = false,
    this.isCompact = false,
  });

  @override
  Widget build(BuildContext context) {
    if (isCompact) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: tier.primaryColor.withOpacity(0.15),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: tier.primaryColor.withOpacity(0.4)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(_getIcon(tier.type), size: 13, color: tier.primaryColor),
            const SizedBox(width: 4),
            Text(
              tier.name,
              style: TextStyle(
                color: tier.primaryColor,
                fontSize: 11,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: MoMoTheme.cardDecoration(
        glow: true,
        glowColor: tier.primaryColor,
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: tier.primaryColor.withOpacity(0.2),
              shape: BoxShape.circle,
              border: Border.all(color: tier.primaryColor.withOpacity(0.6), width: 1.5),
            ),
            child: Icon(_getIcon(tier.type), color: tier.primaryColor, size: 26),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 8,
                  runSpacing: 4,
                  children: [
                    Text(
                      '${tier.name} Tier',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: MoMoColors.textPrimary,
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: tier.badgeBg,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        'Score ${tier.minScore}–${tier.maxScore}',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: tier.primaryColor,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  tier.loanAccessDescription,
                  style: const TextStyle(
                    fontSize: 13,
                    color: MoMoColors.textSecondary,
                    height: 1.3,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  IconData _getIcon(TierType type) {
    switch (type) {
      case TierType.bronze:
        return Icons.shield_outlined;
      case TierType.silver:
        return Icons.verified_rounded;
      case TierType.gold:
        return Icons.workspace_premium_rounded;
      case TierType.platinum:
        return Icons.diamond_rounded;
    }
  }
}
