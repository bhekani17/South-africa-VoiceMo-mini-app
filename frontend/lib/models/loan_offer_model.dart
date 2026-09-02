import 'package:flutter/material.dart';
import 'credit_score_model.dart';

enum LoanStatus {
  active,
  repaid,
  overdue,
  pendingFulfilment,
}

enum LoanProductType {
  airtimeAdvance,
  dataAdvance,
  momoMove,
  emergencyFinance,
  deviceFinance,
  merchantFinance,
}

enum FulfilmentMode {
  operatorQueue,
  transportMerchant,
  userWallet,
  supplierMerchant,
}

class LoanProductDef {
  final LoanProductType type;
  final String title;
  final String categoryTag;
  final TierType requiredTier;
  final double minAmount;
  final double maxAmount;
  final String description;
  final String fulfilmentNote;
  final FulfilmentMode fulfilmentMode;
  final IconData icon;
  final Color themeColor;

  const LoanProductDef({
    required this.type,
    required this.title,
    required this.categoryTag,
    required this.requiredTier,
    required this.minAmount,
    required this.maxAmount,
    required this.description,
    required this.fulfilmentNote,
    required this.fulfilmentMode,
    required this.icon,
    required this.themeColor,
  });

  static const List<LoanProductDef> allProducts = [
    // Tier 2 — GROW
    LoanProductDef(
      type: LoanProductType.airtimeAdvance,
      title: 'Airtime Advance',
      categoryTag: 'Tier 2 • GROW',
      requiredTier: TierType.grow,
      minAmount: 10,
      maxAmount: 200,
      description: 'Micro airtime advance for voice & SMS connectivity.',
      fulfilmentNote: 'Approved by MoCredit • Queued for Operator Fulfilment',
      fulfilmentMode: FulfilmentMode.operatorQueue,
      icon: Icons.phone_android_rounded,
      themeColor: Color(0xFF3B82F6),
    ),
    LoanProductDef(
      type: LoanProductType.dataAdvance,
      title: 'Data Advance',
      categoryTag: 'Tier 2 • GROW',
      requiredTier: TierType.grow,
      minAmount: 25,
      maxAmount: 500,
      description: 'Instant data bundle advance (1GB, 2GB, 5GB).',
      fulfilmentNote: 'Approved by MoCredit • Queued for Operator Fulfilment',
      fulfilmentMode: FulfilmentMode.operatorQueue,
      icon: Icons.wifi_rounded,
      themeColor: Color(0xFF06B6D4),
    ),

    // Tier 3 — THRIVE
    LoanProductDef(
      type: LoanProductType.momoMove,
      title: 'MoMo Move',
      categoryTag: 'Tier 3 • THRIVE',
      requiredTier: TierType.thrive,
      minAmount: 50,
      maxAmount: 1000,
      description: 'Transport advance paying taxi association or bus merchant directly.',
      fulfilmentNote: 'Direct MTN MoMo Disbursement Transfer to Transport Merchant',
      fulfilmentMode: FulfilmentMode.transportMerchant,
      icon: Icons.directions_bus_rounded,
      themeColor: Color(0xFFF59E0B),
    ),
    LoanProductDef(
      type: LoanProductType.emergencyFinance,
      title: 'Emergency Finance',
      categoryTag: 'Tier 3 • THRIVE',
      requiredTier: TierType.thrive,
      minAmount: 100,
      maxAmount: 3000,
      description: 'Instant cash advance disbursed directly to your MoMo wallet.',
      fulfilmentNote: 'Instant MTN MoMo Disbursement Transfer to User MSISDN',
      fulfilmentMode: FulfilmentMode.userWallet,
      icon: Icons.flash_on_rounded,
      themeColor: Color(0xFFEF4444),
    ),

    // Tier 4 — PRIME
    LoanProductDef(
      type: LoanProductType.deviceFinance,
      title: 'Device Finance',
      categoryTag: 'Tier 4 • PRIME',
      requiredTier: TierType.prime,
      minAmount: 500,
      maxAmount: 8000,
      description: 'Finance smartphones, tablets & laptops with verified retail partners.',
      fulfilmentNote: 'Direct MTN MoMo Disbursement Transfer to Certified Device Partner',
      fulfilmentMode: FulfilmentMode.supplierMerchant,
      icon: Icons.devices_other_rounded,
      themeColor: Color(0xFF8B5CF6),
    ),
    LoanProductDef(
      type: LoanProductType.merchantFinance,
      title: 'Merchant & Spaza Finance',
      categoryTag: 'Tier 4 • PRIME',
      requiredTier: TierType.prime,
      minAmount: 1000,
      maxAmount: 10000,
      description: 'Wholesale inventory and stock financing for spaza and township merchants.',
      fulfilmentNote: 'Direct MTN MoMo Disbursement Transfer to FMCG Supplier',
      fulfilmentMode: FulfilmentMode.supplierMerchant,
      icon: Icons.storefront_rounded,
      themeColor: Color(0xFF10B981),
    ),
  ];
}

class LoanCalculation {
  final double principal;
  final int days;
  final double interestRateMonthly;
  final double serviceFee;
  final double interestAmount;
  final double totalRepayable;
  final double weeklyInstallment;
  final DateTime dueDate;

  LoanCalculation({
    required this.principal,
    required this.days,
    required this.interestRateMonthly,
    required this.serviceFee,
    required this.interestAmount,
    required this.totalRepayable,
    required this.weeklyInstallment,
    required this.dueDate,
  });

  factory LoanCalculation.compute({
    required double principal,
    required int days,
    required double interestRateMonthly,
    double initiationFeeRate = 0.02, // 2% MoMo fee
  }) {
    final double serviceFee = (principal * initiationFeeRate).clamp(20.0, 150.0);
    final double interestFraction = (interestRateMonthly / 100.0) * (days / 30.0);
    final double interestAmount = principal * interestFraction;
    final double totalRepayable = principal + serviceFee + interestAmount;
    final double weeks = (days / 7.0).clamp(1.0, 52.0);
    final double weeklyInstallment = totalRepayable / weeks;
    final DateTime dueDate = DateTime.now().add(Duration(days: days));

    return LoanCalculation(
      principal: principal,
      days: days,
      interestRateMonthly: interestRateMonthly,
      serviceFee: serviceFee,
      interestAmount: interestAmount,
      totalRepayable: totalRepayable,
      weeklyInstallment: weeklyInstallment,
      dueDate: dueDate,
    );
  }
}

class ActiveLoan {
  final String id;
  final String title;
  final double principal;
  final double totalRepayable;
  double amountPaid;
  final DateTime disbursedAt;
  final DateTime dueDate;
  LoanStatus status;

  ActiveLoan({
    required this.id,
    required this.title,
    required this.principal,
    required this.totalRepayable,
    this.amountPaid = 0.0,
    required this.disbursedAt,
    required this.dueDate,
    this.status = LoanStatus.active,
  });

  double get remainingBalance => (totalRepayable - amountPaid).clamp(0.0, totalRepayable);
  int get daysRemaining => dueDate.difference(DateTime.now()).inDays.clamp(0, 365);
  double get progress => totalRepayable > 0 ? (amountPaid / totalRepayable).clamp(0.0, 1.0) : 1.0;
}
