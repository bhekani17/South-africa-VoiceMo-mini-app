import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

enum CreditPurchaseCategory {
  spazaInformal,
  groceriesRetail,
  utilitiesBills,
  airtimeData,
  healthPharmacy,
}

extension CreditPurchaseCategoryExt on CreditPurchaseCategory {
  String get label {
    switch (this) {
      case CreditPurchaseCategory.spazaInformal:
        return 'Spaza & Kasi Merchants';
      case CreditPurchaseCategory.groceriesRetail:
        return 'Supermarket & Retail';
      case CreditPurchaseCategory.utilitiesBills:
        return 'Electricity & Bills';
      case CreditPurchaseCategory.airtimeData:
        return 'MTN Airtime & Data';
      case CreditPurchaseCategory.healthPharmacy:
        return 'Pharmacy & Health';
    }
  }

  IconData get icon {
    switch (this) {
      case CreditPurchaseCategory.spazaInformal:
        return Icons.storefront_rounded;
      case CreditPurchaseCategory.groceriesRetail:
        return Icons.shopping_basket_rounded;
      case CreditPurchaseCategory.utilitiesBills:
        return Icons.bolt_rounded;
      case CreditPurchaseCategory.airtimeData:
        return Icons.cell_tower_rounded;
      case CreditPurchaseCategory.healthPharmacy:
        return Icons.local_pharmacy_rounded;
    }
  }

  Color get color {
    switch (this) {
      case CreditPurchaseCategory.spazaInformal:
        return const Color(0xFFF97316);
      case CreditPurchaseCategory.groceriesRetail:
        return const Color(0xFF10B981);
      case CreditPurchaseCategory.utilitiesBills:
        return const Color(0xFFFFCC00);
      case CreditPurchaseCategory.airtimeData:
        return const Color(0xFF3B82F6);
      case CreditPurchaseCategory.healthPharmacy:
        return const Color(0xFFEC4899);
    }
  }
}

enum CreditRepaymentTenure {
  fourteenDaysZeroPercent,
  thirtyDaysPayday,
  threeMonthlySplit,
}

extension CreditRepaymentTenureExt on CreditRepaymentTenure {
  String get title {
    switch (this) {
      case CreditRepaymentTenure.fourteenDaysZeroPercent:
        return 'Pay in 14 Days (0% Interest)';
      case CreditRepaymentTenure.thirtyDaysPayday:
        return 'Pay on Next Payday (30 Days)';
      case CreditRepaymentTenure.threeMonthlySplit:
        return 'Split in 3 Monthly Payments';
    }
  }

  String get subtitle {
    switch (this) {
      case CreditRepaymentTenure.fourteenDaysZeroPercent:
        return 'Zero interest promo if settled within 14 days';
      case CreditRepaymentTenure.thirtyDaysPayday:
        return '3.5% one-off fee on your next monthly inflow';
      case CreditRepaymentTenure.threeMonthlySplit:
        return 'Spread cost over 3 months (5% total service fee)';
    }
  }

  double get feePercentage {
    switch (this) {
      case CreditRepaymentTenure.fourteenDaysZeroPercent:
        return 0.0;
      case CreditRepaymentTenure.thirtyDaysPayday:
        return 0.035;
      case CreditRepaymentTenure.threeMonthlySplit:
        return 0.050;
    }
  }

  int get durationDays {
    switch (this) {
      case CreditRepaymentTenure.fourteenDaysZeroPercent:
        return 14;
      case CreditRepaymentTenure.thirtyDaysPayday:
        return 30;
      case CreditRepaymentTenure.threeMonthlySplit:
        return 90;
    }
  }
}

class CreditPurchaseRecord {
  final String id;
  final String merchantOrItemName;
  final CreditPurchaseCategory category;
  final double purchaseAmount;
  final double totalRepayable;
  final CreditRepaymentTenure tenure;
  final DateTime purchaseDate;
  final DateTime dueDate;
  final String receiptVoucherCode;
  final int scorePointsEarned;
  final bool isRepaid;

  const CreditPurchaseRecord({
    required this.id,
    required this.merchantOrItemName,
    required this.category,
    required this.purchaseAmount,
    required this.totalRepayable,
    required this.tenure,
    required this.purchaseDate,
    required this.dueDate,
    required this.receiptVoucherCode,
    this.scorePointsEarned = 15,
    this.isRepaid = false,
  });

  String get formattedAmount => NumberFormat.currency(locale: 'en_ZA', symbol: 'R ').format(purchaseAmount);
  String get formattedTotalRepayable => NumberFormat.currency(locale: 'en_ZA', symbol: 'R ').format(totalRepayable);
  String get formattedDueDate => DateFormat('dd MMM yyyy').format(dueDate);
}
