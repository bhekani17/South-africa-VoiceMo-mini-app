import 'package:flutter/material.dart';
import '../theme/momo_theme.dart';

enum TierType {
  bronze,
  silver,
  gold,
  platinum,
}

class CreditTier {
  final TierType type;
  final String name;
  final int minScore;
  final int maxScore;
  final Color primaryColor;
  final Color badgeBg;
  final String loanAccessDescription;
  final double maxLoanLimit;
  final double minInterestRate;
  final List<String> perks;

  const CreditTier({
    required this.type,
    required this.name,
    required this.minScore,
    required this.maxScore,
    required this.primaryColor,
    required this.badgeBg,
    required this.loanAccessDescription,
    required this.maxLoanLimit,
    required this.minInterestRate,
    required this.perks,
  });

  String get maxLoanLimitFormatted => 'R ${maxLoanLimit.toStringAsFixed(0)}';

  static const CreditTier bronze = CreditTier(
    type: TierType.bronze,
    name: 'Bronze',
    minScore: 0,
    maxScore: 400,
    primaryColor: MoMoColors.bronze,
    badgeBg: Color(0xFF451A03),
    loanAccessDescription: 'Building transaction footprint to unlock Available to Spend credit limit',
    maxLoanLimit: 0,
    minInterestRate: 0.0,
    perks: [
      'Free MoMo P2P Transfers & Payments',
      'AI Financial Health Coach & Spending Tracker',
      'Score Booster Checklist to unlock Spend Credit',
    ],
  );

  static const CreditTier silver = CreditTier(
    type: TierType.silver,
    name: 'Silver',
    minScore: 401,
    maxScore: 650,
    primaryColor: MoMoColors.silver,
    badgeBg: Color(0xFF334155),
    loanAccessDescription: 'Up to R1,500 Available to Spend at Spaza shops, groceries & bills',
    maxLoanLimit: 1500,
    minInterestRate: 0.0,
    perks: [
      'R1,500 Available to Spend on goods & bills',
      '0% Interest when settled within 14 days',
      'Direct checkout at verified Spaza merchants',
    ],
  );

  static const CreditTier gold = CreditTier(
    type: TierType.gold,
    name: 'Gold',
    minScore: 651,
    maxScore: 850,
    primaryColor: MoMoColors.gold,
    badgeBg: Color(0xFF451A03),
    loanAccessDescription: 'Up to R5,000 Available to Spend with 0% 14-day grace period',
    maxLoanLimit: 5000,
    minInterestRate: 0.0,
    perks: [
      'R5,000 Available to Spend immediately',
      '14-Day 0% interest on Spaza & retail checkout',
      'Overdraft protection for Eskom power & bills',
      'Zero application delay — ready in wallet',
    ],
  );

  static const CreditTier platinum = CreditTier(
    type: TierType.platinum,
    name: 'Platinum',
    minScore: 851,
    maxScore: 1000,
    primaryColor: MoMoColors.platinum,
    badgeBg: Color(0xFF083344),
    loanAccessDescription: 'VIP R15,000 Available to Spend across all merchants & services',
    maxLoanLimit: 15000,
    minInterestRate: 0.0,
    perks: [
      'R15,000 VIP Available to Spend limit',
      'Priority 0% 14-day BNPL merchant checkout',
      'Instant Eskom power & utility overdraft',
      'High-yield investment credit score booster',
    ],
  );

  static CreditTier fromScore(int score) {
    if (score <= 400) return bronze;
    if (score <= 650) return silver;
    if (score <= 850) return gold;
    return platinum;
  }

  CreditTier? get nextTier {
    switch (type) {
      case TierType.bronze:
        return silver;
      case TierType.silver:
        return gold;
      case TierType.gold:
        return platinum;
      case TierType.platinum:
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
