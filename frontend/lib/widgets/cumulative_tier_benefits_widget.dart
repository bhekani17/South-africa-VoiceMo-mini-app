import 'package:flutter/material.dart';
import '../models/credit_score_model.dart';
import '../models/loan_offer_model.dart';
import '../theme/momo_theme.dart';
import 'product_advance_sheet.dart';
import 'three_d_glass_card.dart';

class CumulativeTierBenefitsWidget extends StatelessWidget {
  final CreditTier currentTier;
  final int currentScore;

  const CumulativeTierBenefitsWidget({
    super.key,
    required this.currentTier,
    required this.currentScore,
  });

  @override
  Widget build(BuildContext context) {
    // Determine unlocked tier indexes (0: Start, 1: Grow, 2: Thrive, 3: Prime)
    final int tierIndex = _tierIndex(currentTier.type);
    final dynamicCap = currentTier.calculateDynamicCap(currentScore);
    final maxCap = currentTier.maxLoanLimit;

    // Calculate score progression fraction inside current tier
    final tierScoreRange = currentTier.maxScore - currentTier.minScore;
    final scoreProgressInTier = tierScoreRange > 0
        ? ((currentScore - currentTier.minScore) / tierScoreRange).clamp(0.0, 1.0)
        : 1.0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // 1. 3D Glassmorphic Dynamic Credit Cap Card
        ThreeDGlassCard(
          isDark: true,
          glowColor: currentTier.primaryColor,
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: MoMoColors.teal.withOpacity(0.2),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.account_balance_wallet_rounded, color: MoMoColors.tealAccent, size: 16),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '${currentTier.name} TIER BORROWING CAP',
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          color: Colors.white70,
                          letterSpacing: 0.8,
                        ),
                      ),
                    ],
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: currentTier.primaryColor.withOpacity(0.25),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: currentTier.primaryColor.withOpacity(0.6)),
                    ),
                    child: Text(
                      'Score: $currentScore / 1000',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w900,
                        color: currentTier.primaryColor,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              Row(
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  Text(
                    maxCap > 0 ? 'R ${dynamicCap.toStringAsFixed(0)}' : 'Credit Health Mode',
                    style: const TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.w900,
                      color: Colors.white,
                      letterSpacing: -0.5,
                    ),
                  ),
                  if (maxCap > 0) ...[
                    const SizedBox(width: 6),
                    Text(
                      'of ${currentTier.maxLoanLimitFormatted} max cap',
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: Colors.white70,
                      ),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 4),
              Text(
                maxCap > 0
                    ? 'As your credit score increases, your borrowing limit dynamically grows to R ${maxCap.toStringAsFixed(0)}'
                    : 'Improve score to 400+ to unlock Tier 2 GROW (R500 credit cap)',
                style: const TextStyle(
                  fontSize: 11,
                  color: Colors.white60,
                  height: 1.3,
                ),
              ),
              const SizedBox(height: 12),

              // 3D Glass Tube Progress Bar
              Stack(
                children: [
                  Container(
                    height: 10,
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.12),
                      borderRadius: BorderRadius.circular(5),
                    ),
                  ),
                  FractionallySizedBox(
                    widthFactor: scoreProgressInTier,
                    child: Container(
                      height: 10,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            MoMoColors.teal,
                            currentTier.primaryColor,
                          ],
                        ),
                        borderRadius: BorderRadius.circular(5),
                        boxShadow: [
                          BoxShadow(
                            color: currentTier.primaryColor.withOpacity(0.5),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Section Header
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'UNLOCKED FOR YOU',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w900,
                    color: MoMoColors.textPrimary,
                    letterSpacing: 0.8,
                  ),
                ),
                SizedBox(height: 2),
                Text(
                  'Cumulative advances & credit limits expand automatically',
                  style: TextStyle(fontSize: 11, color: MoMoColors.textSecondary),
                ),
              ],
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: MoMoColors.tealLight,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: MoMoColors.teal.withOpacity(0.3)),
              ),
              child: Text(
                'Tier ${tierIndex + 1} of 4 Active',
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  color: MoMoColors.teal,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),

        // Horizontal 3D Quick Access Product Cards
        SizedBox(
          height: 112,
          child: ListView(
            scrollDirection: Axis.horizontal,
            children: [
              _buildProductQuickCard(
                context,
                title: 'MoMo Move',
                subtitle: 'Transport Finance',
                creditLimit: 'Up to R1,000',
                icon: Icons.directions_bus_rounded,
                color: MoMoColors.teal,
                isUnlocked: tierIndex >= 2,
                requiredTierLabel: 'Tier 3 (THRIVE)',
                onTap: () => ProductAdvanceSheet.show(
                  context,
                  LoanProductDef.allProducts.firstWhere((p) => p.type == LoanProductType.momoMove),
                ),
              ),
              _buildProductQuickCard(
                context,
                title: 'Airtime',
                subtitle: 'Advance',
                creditLimit: 'Up to R200',
                icon: Icons.phone_android_rounded,
                color: MoMoColors.yellowDark,
                isUnlocked: tierIndex >= 1,
                requiredTierLabel: 'Tier 2 (GROW)',
                badgeCount: '1',
                onTap: () => ProductAdvanceSheet.show(
                  context,
                  LoanProductDef.allProducts.firstWhere((p) => p.type == LoanProductType.airtimeAdvance),
                ),
              ),
              _buildProductQuickCard(
                context,
                title: 'Emergency',
                subtitle: 'Direct Cash',
                creditLimit: 'Up to R3,000',
                icon: Icons.flash_on_rounded,
                color: const Color(0xFF10B981),
                isUnlocked: tierIndex >= 2,
                requiredTierLabel: 'Tier 3 (THRIVE)',
                onTap: () => ProductAdvanceSheet.show(
                  context,
                  LoanProductDef.allProducts.firstWhere((p) => p.type == LoanProductType.emergencyFinance),
                ),
              ),
              _buildProductQuickCard(
                context,
                title: 'Device',
                subtitle: 'Finance',
                creditLimit: 'Up to R8,000',
                icon: Icons.devices_other_rounded,
                color: MoMoColors.purple,
                isUnlocked: tierIndex >= 3,
                requiredTierLabel: 'Tier 4 (PRIME)',
                onTap: () => ProductAdvanceSheet.show(
                  context,
                  LoanProductDef.allProducts.firstWhere((p) => p.type == LoanProductType.deviceFinance),
                ),
              ),
              _buildProductQuickCard(
                context,
                title: 'Merchant',
                subtitle: 'Spaza Capital',
                creditLimit: 'Up to R15,000',
                icon: Icons.storefront_rounded,
                color: const Color(0xFFF97316),
                isUnlocked: tierIndex >= 3,
                requiredTierLabel: 'Tier 4 (PRIME)',
                onTap: () => ProductAdvanceSheet.show(
                  context,
                  LoanProductDef.allProducts.firstWhere((p) => p.type == LoanProductType.merchantFinance),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),

        // 3D Glass Breakdown of All 4 Tiers & Their Rand Caps
        ThreeDGlassCard(
          isDark: false,
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Row(
                children: [
                  Icon(Icons.layers_rounded, color: MoMoColors.teal, size: 18),
                  SizedBox(width: 8),
                  Text(
                    'Hierarchical Tier Credit Caps',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                      color: MoMoColors.textPrimary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),

              _buildTierProgressRow(
                tierNum: '1',
                title: 'START (Score 0–399)',
                subtitle: 'Credit Health & AI Coach',
                randCapBadge: 'Assessment Mode',
                isUnlocked: true,
                isCurrent: tierIndex == 0,
                currentScore: currentScore,
                color: MoMoColors.tier1Start,
                unlockedItems: [
                  'Credit Health Assessment & 0–1000 Score',
                  'AI Financial Health Coach & Spending Insights',
                  'Next Tier Roadmap to unlock R500 Credit Cap',
                ],
              ),
              const Divider(color: MoMoColors.borderSubtle, height: 22),

              _buildTierProgressRow(
                tierNum: '2',
                title: 'GROW (Score 400–599)',
                subtitle: 'Airtime & Data Advances',
                randCapBadge: 'Max Cap: R 500',
                activeCap: tierIndex == 1 ? dynamicCap : null,
                isUnlocked: tierIndex >= 1,
                isCurrent: tierIndex == 1,
                currentScore: currentScore,
                color: MoMoColors.tier2Grow,
                unlockedItems: [
                  'MTN Airtime Advance (R10–R200)',
                  'MTN Data Bundle Advance (1GB–5GB)',
                  'Shared Repayment via MoMo Collections',
                  '✓ Retains ALL Tier 1 Health & AI Tools',
                ],
              ),
              const Divider(color: MoMoColors.borderSubtle, height: 22),

              _buildTierProgressRow(
                tierNum: '3',
                title: 'THRIVE (Score 600–799)',
                subtitle: 'MoMo Move & Emergency Cash',
                randCapBadge: 'Max Cap: R 3,000',
                activeCap: tierIndex == 2 ? dynamicCap : null,
                isUnlocked: tierIndex >= 2,
                isCurrent: tierIndex == 2,
                currentScore: currentScore,
                color: MoMoColors.yellowDark,
                unlockedItems: [
                  'MoMo Move (Direct Transport Merchant Payouts)',
                  'Emergency Finance (Direct Cash to MoMo Wallet)',
                  'Instant MoMo Disbursement Transfer',
                  '✓ Retains ALL Tier 1 & Tier 2 Advances',
                ],
              ),
              const Divider(color: MoMoColors.borderSubtle, height: 22),

              _buildTierProgressRow(
                tierNum: '4',
                title: 'PRIME (Score 800–1000)',
                subtitle: 'Device & Merchant Finance',
                randCapBadge: 'Max Cap: R 15,000',
                activeCap: tierIndex == 3 ? dynamicCap : null,
                isUnlocked: tierIndex >= 3,
                isCurrent: tierIndex == 3,
                currentScore: currentScore,
                color: MoMoColors.tier4Prime,
                unlockedItems: [
                  'Device Finance (Smartphones & Laptops)',
                  'Merchant & Spaza Inventory Financing',
                  'Partner Layer BNPL Instant Approvals',
                  '✓ Full Cumulative Access to All 4 Tiers',
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  int _tierIndex(TierType type) {
    switch (type) {
      case TierType.start:
        return 0;
      case TierType.grow:
        return 1;
      case TierType.thrive:
        return 2;
      case TierType.prime:
        return 3;
    }
  }

  Widget _buildProductQuickCard(
    BuildContext context, {
    required String title,
    required String subtitle,
    required String creditLimit,
    required IconData icon,
    required Color color,
    required bool isUnlocked,
    required String requiredTierLabel,
    String? badgeCount,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 118,
        margin: const EdgeInsets.only(right: 10),
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: isUnlocked ? Colors.white : MoMoColors.surfaceLight,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isUnlocked ? color.withOpacity(0.35) : MoMoColors.borderSubtle,
            width: isUnlocked ? 1.5 : 1,
          ),
          boxShadow: isUnlocked
              ? [
                  BoxShadow(
                    color: color.withOpacity(0.12),
                    blurRadius: 12,
                    offset: const Offset(0, 5),
                  ),
                ]
              : null,
        ),
        child: Stack(
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: isUnlocked ? color.withOpacity(0.15) : Colors.white,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    icon,
                    color: isUnlocked ? color : MoMoColors.textMuted,
                    size: 20,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    color: isUnlocked ? MoMoColors.textPrimary : MoMoColors.textSecondary,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  isUnlocked ? creditLimit : requiredTierLabel,
                  style: TextStyle(
                    fontSize: 9,
                    fontWeight: FontWeight.w700,
                    color: isUnlocked ? color : MoMoColors.textMuted,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
            if (!isUnlocked)
              Positioned(
                top: 0,
                right: 0,
                child: Icon(Icons.lock_rounded, size: 14, color: MoMoColors.textMuted),
              )
            else if (badgeCount != null)
              Positioned(
                top: 0,
                right: 0,
                child: Container(
                  width: 16,
                  height: 16,
                  decoration: const BoxDecoration(
                    color: MoMoColors.yellow,
                    shape: BoxShape.circle,
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    badgeCount,
                    style: const TextStyle(
                      fontSize: 9,
                      fontWeight: FontWeight.w900,
                      color: MoMoColors.darkNavy,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildTierProgressRow({
    required String tierNum,
    required String title,
    required String subtitle,
    required String randCapBadge,
    double? activeCap,
    required bool isUnlocked,
    required bool isCurrent,
    required int currentScore,
    required Color color,
    required List<String> unlockedItems,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              width: 26,
              height: 26,
              decoration: BoxDecoration(
                color: isUnlocked ? color : MoMoColors.surfaceLight,
                shape: BoxShape.circle,
                border: Border.all(
                  color: isCurrent ? MoMoColors.darkNavy : Colors.transparent,
                  width: 2,
                ),
              ),
              alignment: Alignment.center,
              child: isUnlocked
                  ? const Icon(Icons.check_rounded, color: Colors.white, size: 16)
                  : Text(
                      tierNum,
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        color: MoMoColors.textMuted,
                      ),
                    ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        title,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                          color: isUnlocked ? MoMoColors.textPrimary : MoMoColors.textSecondary,
                        ),
                      ),
                      if (isCurrent) ...[
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                          decoration: BoxDecoration(
                            color: color.withOpacity(0.15),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            'CURRENT',
                            style: TextStyle(
                              fontSize: 9,
                              fontWeight: FontWeight.w900,
                              color: color,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  Text(
                    subtitle,
                    style: const TextStyle(fontSize: 11, color: MoMoColors.textSecondary),
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: isUnlocked ? color.withOpacity(0.12) : MoMoColors.surfaceLight,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: isUnlocked ? color.withOpacity(0.4) : MoMoColors.borderSubtle,
                ),
              ),
              child: Text(
                activeCap != null ? 'Cap: R ${activeCap.toStringAsFixed(0)}' : randCapBadge,
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                  color: isUnlocked ? (isCurrent ? color : MoMoColors.textPrimary) : MoMoColors.textMuted,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Padding(
          padding: const EdgeInsets.only(left: 36),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: unlockedItems.map((item) {
              final isInherited = item.startsWith('✓');
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 2),
                child: Row(
                  children: [
                    Icon(
                      isInherited ? Icons.add_link_rounded : Icons.circle,
                      size: isInherited ? 12 : 5,
                      color: isUnlocked
                          ? (isInherited ? MoMoColors.teal : color)
                          : MoMoColors.textMuted,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        item,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: isInherited ? FontWeight.w700 : FontWeight.w500,
                          color: isUnlocked
                              ? (isInherited ? MoMoColors.tealDark : MoMoColors.textSecondary)
                              : MoMoColors.textMuted,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }
}
