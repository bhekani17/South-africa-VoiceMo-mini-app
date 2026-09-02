import 'package:flutter/material.dart';

enum BillCategoryType {
  electricity,
  entertainment,
  waterMunicipal,
  airtimeData,
  education,
}

class BillServiceItem {
  final String id;
  final String title;
  final String subtitle;
  final String providerName;
  final BillCategoryType category;
  final IconData icon;
  final Color accentColor;
  final List<double> presetAmounts;
  final String accountPrompt;
  final String exampleAccount;

  const BillServiceItem({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.providerName,
    required this.category,
    required this.icon,
    required this.accentColor,
    required this.presetAmounts,
    required this.accountPrompt,
    required this.exampleAccount,
  });

  static const List<BillServiceItem> defaultServices = [
    BillServiceItem(
      id: 'eskom_prepaid',
      title: 'Eskom Prepaid Electricity',
      subtitle: 'Instant meter token & receipt',
      providerName: 'Eskom Direct',
      category: BillCategoryType.electricity,
      icon: Icons.bolt_rounded,
      accentColor: Color(0xFFFFCC00),
      presetAmounts: [50, 100, 200, 500],
      accountPrompt: 'Meter Number (11 digits)',
      exampleAccount: '0714 5892 119',
    ),
    BillServiceItem(
      id: 'dstv_subscription',
      title: 'DSTV & Streaming',
      subtitle: 'Compact, Premium & Access',
      providerName: 'MultiChoice South Africa',
      category: BillCategoryType.entertainment,
      icon: Icons.tv_rounded,
      accentColor: Color(0xFF06B6D4),
      presetAmounts: [129, 299, 449, 799],
      accountPrompt: 'Smartcard / Customer Number',
      exampleAccount: '1048 2951 88',
    ),
    BillServiceItem(
      id: 'municipal_water',
      title: 'Municipal Water & Rates',
      subtitle: 'City of JHB, Cape Town, eThekwini',
      providerName: 'Municipal Utilities',
      category: BillCategoryType.waterMunicipal,
      icon: Icons.water_drop_rounded,
      accentColor: Color(0xFF3B82F6),
      presetAmounts: [150, 300, 600, 1200],
      accountPrompt: 'Municipal Account Number',
      exampleAccount: '5589 1102 447',
    ),
    BillServiceItem(
      id: 'mtn_airtime_data',
      title: 'MTN Airtime & Data Bundles',
      subtitle: 'Voice, WhatsApp & High-Speed Data',
      providerName: 'MTN MoMo Connect',
      category: BillCategoryType.airtimeData,
      icon: Icons.cell_tower_rounded,
      accentColor: Color(0xFF10B981),
      presetAmounts: [29, 59, 149, 299],
      accountPrompt: 'Phone Number (+27)',
      exampleAccount: '083 459 2811',
    ),
  ];
}

class BillPaymentTransaction {
  final String id;
  final String serviceTitle;
  final String accountOrMeter;
  final double amount;
  final DateTime timestamp;
  final String? generatedToken; // e.g. "4591-2849-1192-3841" for Eskom
  final int pointsAwarded;

  BillPaymentTransaction({
    required this.id,
    required this.serviceTitle,
    required this.accountOrMeter,
    required this.amount,
    required this.timestamp,
    this.generatedToken,
    this.pointsAwarded = 15,
  });
}
