import 'package:flutter/material.dart';
import '../theme/momo_theme.dart';

enum SpendingCategoryType {
  informalSpaza,
  groceries,
  utilities,
  transport,
  airtimeData,
  discretionary,
}

class SpendingCategory {
  final SpendingCategoryType type;
  final String title;
  final double amount;
  final double percentage;
  final int transactionCount;
  final IconData icon;
  final Color color;
  final bool isInformalOrSmallBiz;
  final String creditSignalBenefit;

  const SpendingCategory({
    required this.type,
    required this.title,
    required this.amount,
    required this.percentage,
    required this.transactionCount,
    required this.icon,
    required this.color,
    this.isInformalOrSmallBiz = false,
    required this.creditSignalBenefit,
  });
}

class InformalMerchantRecord {
  final String merchantName;
  final String category;
  final String location;
  final double totalSpent;
  final int visitCount;
  final int scorePointsEarned;
  final DateTime lastVisit;
  final IconData icon;

  const InformalMerchantRecord({
    required this.merchantName,
    required this.category,
    required this.location,
    required this.totalSpent,
    required this.visitCount,
    required this.scorePointsEarned,
    required this.lastVisit,
    required this.icon,
  });
}

enum InvestmentRiskLevel {
  veryLow,
  low,
  moderate,
  growth,
}

class LocalInvestmentProduct {
  final String id;
  final String title;
  final String tag;
  final String returnRateDescription; // e.g. "9.75% Fixed p.a."
  final double expectedReturnAnnual;
  final double minimumInvestment;
  final InvestmentRiskLevel riskLevel;
  final String description;
  final String whyLocalMatters;
  final int scoreBoostPoints;
  final IconData icon;
  final Color accentColor;
  final bool isGovtBacked;

  const LocalInvestmentProduct({
    required this.id,
    required this.title,
    required this.tag,
    required this.returnRateDescription,
    required this.expectedReturnAnnual,
    required this.minimumInvestment,
    required this.riskLevel,
    required this.description,
    required this.whyLocalMatters,
    required this.scoreBoostPoints,
    required this.icon,
    required this.accentColor,
    this.isGovtBacked = false,
  });

  static List<LocalInvestmentProduct> defaultProducts = [
    const LocalInvestmentProduct(
      id: 'rsa_retail_bonds',
      title: 'RSA Retail Savings Bonds',
      tag: 'Treasury Guaranteed',
      returnRateDescription: '9.75% p.a. Fixed (2-Yr)',
      expectedReturnAnnual: 9.75,
      minimumInvestment: 500.0,
      riskLevel: InvestmentRiskLevel.veryLow,
      description: 'Zero fee, capital guaranteed government bonds issued directly by National Treasury of South Africa.',
      whyLocalMatters: 'Direct sovereign backing gives maximum safety and adds +25 points to your Credit Stability Factor.',
      scoreBoostPoints: 25,
      icon: Icons.account_balance_rounded,
      accentColor: MoMoColors.success,
      isGovtBacked: true,
    ),
    const LocalInvestmentProduct(
      id: 'momo_digital_stokvel',
      title: 'MoMo High-Yield Stokvel',
      tag: 'Community Wealth Pool',
      returnRateDescription: '8.80% p.a. Compounded',
      expectedReturnAnnual: 8.80,
      minimumInvestment: 150.0,
      riskLevel: InvestmentRiskLevel.low,
      description: 'Digitized traditional South African rotational stokvel pool with collective interest bonuses and loan underwriting.',
      whyLocalMatters: 'Demonstrates community financial consistency and boosts Inflow/Repayment consistency signals.',
      scoreBoostPoints: 20,
      icon: Icons.groups_rounded,
      accentColor: MoMoColors.yellow,
    ),
    const LocalInvestmentProduct(
      id: 'satrix_top40_etf',
      title: 'Satrix Top 40 SA Index ETF',
      tag: 'JSE Top 40 Equity Index',
      returnRateDescription: '12.40% Historical Avg',
      expectedReturnAnnual: 12.40,
      minimumInvestment: 100.0,
      riskLevel: InvestmentRiskLevel.moderate,
      description: 'Own fractional shares of South Africa’s largest 40 companies on the Johannesburg Stock Exchange.',
      whyLocalMatters: 'Builds long-term inflation-beating wealth while establishing asset-backed credit profile.',
      scoreBoostPoints: 30,
      icon: Icons.trending_up_rounded,
      accentColor: MoMoColors.info,
    ),
    const LocalInvestmentProduct(
      id: 'kasi_sme_crowdfund',
      title: 'Township SME Growth Vault',
      tag: 'Small Business Crowdlending',
      returnRateDescription: '11.50% Target Yield',
      expectedReturnAnnual: 11.50,
      minimumInvestment: 200.0,
      riskLevel: InvestmentRiskLevel.growth,
      description: 'Fund verified local Spaza shops, township bakeries, and logistics operators with automated returns.',
      whyLocalMatters: 'Directly finances local community growth while generating superior recurring returns.',
      scoreBoostPoints: 35,
      icon: Icons.storefront_rounded,
      accentColor: Color(0xFFF97316),
    ),
    const LocalInvestmentProduct(
      id: 'momo_liquidity_fund',
      title: 'MoMo Instant Access Money Market',
      tag: 'Daily Interest Liquidity Payout',
      returnRateDescription: '7.95% Daily Compound',
      expectedReturnAnnual: 7.95,
      minimumInvestment: 50.0,
      riskLevel: InvestmentRiskLevel.veryLow,
      description: 'Instant liquidity emergency fund that earns daily interest without locking your cash.',
      whyLocalMatters: 'Maintains wallet liquidity buffer, directly improving your 15% Wallet Balance Stability score factor.',
      scoreBoostPoints: 15,
      icon: Icons.savings_rounded,
      accentColor: MoMoColors.platinum,
    ),
  ];
}

class UserInvestmentHolding {
  final String id;
  final LocalInvestmentProduct product;
  final double investedAmount;
  final double currentValue;
  final double earningsToDate;
  final DateTime investedDate;

  UserInvestmentHolding({
    required this.id,
    required this.product,
    required this.investedAmount,
    required this.currentValue,
    required this.earningsToDate,
    required this.investedDate,
  });
}

class AiAdvisorChatTurn {
  final String id;
  final String text;
  final bool isFromAi;
  final DateTime timestamp;
  final List<String>? actionSuggestions;
  final LocalInvestmentProduct? recommendedProduct;
  final String? creditImpactTag;

  AiAdvisorChatTurn({
    required this.id,
    required this.text,
    required this.isFromAi,
    required this.timestamp,
    this.actionSuggestions,
    this.recommendedProduct,
    this.creditImpactTag,
  });
}
