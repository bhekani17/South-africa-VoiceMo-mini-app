import 'package:flutter/material.dart';
import '../theme/momo_theme.dart';

enum TierType {
  start,
  grow,
  thrive,
  prime;

  // Backward compatibility getters
  static TierType get bronze => TierType.start;
  static TierType get silver => TierType.grow;
  static TierType get gold => TierType.thrive;
  static TierType get platinum => TierType.prime;
}

class CreditTier {
  final TierType type;
  final String name;
  final String tierLevel;
  final int minScore;
  final int maxScore;
  final Color primaryColor;
  final Color badgeBg;
  final String loanAccessDescription;
  final double minLoanLimit;
  final double maxLoanLimit;
  final double minInterestRate;
  final List<String> perks;

  const CreditTier({
    required this.type,
    required this.name,
    this.tierLevel = 'Tier 1',
    required this.minScore,
    required this.maxScore,
    required this.primaryColor,
    required this.badgeBg,
    required this.loanAccessDescription,
    required this.minLoanLimit,
    required this.maxLoanLimit,
    required this.minInterestRate,
    required this.perks,
  });

  String get maxLoanLimitFormatted => 'R ${maxLoanLimit.toStringAsFixed(0)}';
  String get minLoanLimitFormatted => 'R ${minLoanLimit.toStringAsFixed(0)}';
  String get fullTitle => '$tierLevel — $name';

  /// Dynamically scales available credit amount inside this tier as score grows
  double calculateDynamicCap(int score) {
    if (maxLoanLimit <= 0) return 0;
    final clamped = score.clamp(minScore, maxScore);
    final range = (maxScore - minScore);
    if (range <= 0) return maxLoanLimit;
    final fraction = (clamped - minScore) / range;
    final rawCap = minLoanLimit + (fraction * (maxLoanLimit - minLoanLimit));
    
    // Round to clean multiples (R10 for Tier 2, R50 for Tier 3, R100 for Tier 4)
    if (maxLoanLimit <= 500) {
      return (rawCap / 10).round() * 10.0;
    } else if (maxLoanLimit <= 3000) {
      return (rawCap / 50).round() * 50.0;
    } else {
      return (rawCap / 100).round() * 100.0;
    }
  }

  String dynamicCapFormatted(int score) => 'R ${calculateDynamicCap(score).toStringAsFixed(0)}';

  static const CreditTier start = CreditTier(
    type: TierType.start,
    name: 'START',
    tierLevel: 'Tier 1',
    minScore: 0,
    maxScore: 399,
    primaryColor: MoMoColors.tier1Start,
    badgeBg: Color(0xFF003D3F),
    loanAccessDescription: 'Credit health assessment, score, recommendations & tier calculation',
    minLoanLimit: 0,
    maxLoanLimit: 0,
    minInterestRate: 0.0,
    perks: [
      'Credit Health Assessment & 0–1000 Score',
      'AI Financial Health Coach & Spending Insights',
      'Score Booster Checklist to unlock Tier 2 GROW',
    ],
  );

  static const CreditTier grow = CreditTier(
    type: TierType.grow,
    name: 'GROW',
    tierLevel: 'Tier 2',
    minScore: 400,
    maxScore: 599,
    primaryColor: MoMoColors.tier2Grow,
    badgeBg: Color(0xFF083344),
    loanAccessDescription: 'Airtime & Data advances with shared MoMo Collections repayment',
    minLoanLimit: 50,
    maxLoanLimit: 500,
    minInterestRate: 0.0,
    perks: [
      'Airtime Advance & Data Advance',
      'Approved by MoCredit • Operator Fulfilment',
      'Shared Repayment Flow via MoMo Collections',
    ],
  );

  static const CreditTier thrive = CreditTier(
    type: TierType.thrive,
    name: 'THRIVE',
    tierLevel: 'Tier 3',
    minScore: 600,
    maxScore: 700,
    primaryColor: MoMoColors.tier3Thrive,
    badgeBg: Color(0xFF451A03),
    loanAccessDescription: 'MoMo Move transport advance & Emergency Finance via MoMo Disbursements',
    minLoanLimit: 600,
    maxLoanLimit: 3000,
    minInterestRate: 0.0,
    perks: [
      'MoMo Move (Taxi & Transit Merchant Disbursements)',
      'Emergency Finance (Direct Cash to MoMo Wallet)',
      'Instant MTN MoMo Disbursement Transfer',
    ],
  );

  static const CreditTier prime = CreditTier(
    type: TierType.prime,
    name: 'PRIME',
    tierLevel: 'Tier 4',
    minScore: 701,
    maxScore: 1000,
    primaryColor: MoMoColors.tier4Prime,
    badgeBg: Color(0xFF2E1065),
    loanAccessDescription: 'Device Finance & Merchant Capital via MoMo Disbursements + Partner Offers',
    minLoanLimit: 3500,
    maxLoanLimit: 15000,
    minInterestRate: 0.0,
    perks: [
      'Device Finance (Smartphones & Laptops paid to supplier)',
      'Merchant & Spaza Finance (Wholesale inventory paid to supplier)',
      'Partner Layer BNPL offers & Priority Underwriting',
    ],
  );

  // Backward compatibility getters
  static CreditTier get bronze => start;
  static CreditTier get silver => grow;
  static CreditTier get gold => thrive;
  static CreditTier get platinum => prime;

  static CreditTier fromScore(int score) {
    if (score <= 399) return start;
    if (score <= 599) return grow;
    if (score <= 700) return thrive;
    return prime;
  }

  CreditTier? get nextTier {
    switch (type) {
      case TierType.start:
        return grow;
      case TierType.grow:
        return thrive;
      case TierType.thrive:
        return prime;
      case TierType.prime:
        return null;
    }
  }
}

enum FactorImpact {
  positive,
  neutral,
  negative,
}

enum FactorCategory {
  repaymentHistory,
  incomeRegularity,
  balanceStability,
  transactionConsistency,
  accountAgeKyc,
  billPayments,
  airtimeSignal,
}

class ScoreFactor {
  final FactorCategory category;
  final String title;
  final double weightPercentage; // e.g., 35.0 for 35%
  final double ratingScore; // 0.0 to 1.0 (internal rating)
  final String statusLabel; // e.g. "Excellent", "Good", "Needs Work", "Critical"
  final FactorImpact impact;
  final String summary;
  final String whyItMatters;
  final List<String> details;
  final String actionableTip;
  final IconData icon;

  const ScoreFactor({
    required this.category,
    required this.title,
    required this.weightPercentage,
    required this.ratingScore,
    required this.statusLabel,
    required this.impact,
    required this.summary,
    required this.whyItMatters,
    required this.details,
    required this.actionableTip,
    required this.icon,
  });

  Color get impactColor {
    switch (impact) {
      case FactorImpact.positive:
        return MoMoColors.success;
      case FactorImpact.neutral:
        return MoMoColors.warning;
      case FactorImpact.negative:
        return MoMoColors.danger;
    }
  }
}

class ScoreHistoryPoint {
  final DateTime date;
  final int score;
  final int delta;
  final String note;
  final String triggerEvent;

  const ScoreHistoryPoint({
    required this.date,
    required this.score,
    required this.delta,
    required this.note,
    required this.triggerEvent,
  });
}

class SimulatorAction {
  final String id;
  final String title;
  final String subtitle;
  final int pointsBoost;
  final FactorCategory category;
  final IconData icon;

  const SimulatorAction({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.pointsBoost,
    required this.category,
    required this.icon,
  });
}
