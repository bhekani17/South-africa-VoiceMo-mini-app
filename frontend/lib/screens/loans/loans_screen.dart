import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../theme/momo_theme.dart';
import '../../state/app_state.dart';
import '../../models/credit_score_model.dart';
import '../../models/loan_offer_model.dart';
import '../../models/credit_purchase_model.dart';
import '../../widgets/buy_with_credit_sheet.dart';
import '../../widgets/product_advance_sheet.dart';

class LoansScreen extends StatefulWidget {
  const LoansScreen({super.key});

  @override
  State<LoansScreen> createState() => _LoansScreenState();
}

class _LoansScreenState extends State<LoansScreen> {
  final _currencyFormat = NumberFormat.currency(locale: 'en_ZA', symbol: 'R ');

  void _openSpendSheet(BuildContext context, {CreditPurchaseCategory? category}) {
    BuyWithCreditSheet.show(context, initialCategory: category);
  }

  void _handleRepay(BuildContext context, String purchaseId, String merchantName, double amount) {
    final appState = AppScope.of(context);
    final success = appState.repayCreditPurchase(purchaseId);

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Settled ${_currencyFormat.format(amount)} for $merchantName! Credit score boosted.'),
          backgroundColor: MoMoColors.success,
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Insufficient wallet balance to settle. Please Cash-In first.'),
          backgroundColor: MoMoColors.error,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final appState = AppScope.of(context);
    final tier = appState.currentTier;
    final available = appState.availableCreditLimit;
    final totalLimit = appState.totalCreditLimit;
    final used = appState.usedCreditLimit;
    final creditPurchases = appState.creditPurchases;

    return Scaffold(
      backgroundColor: MoMoColors.navyBackground,
      appBar: AppBar(
        backgroundColor: MoMoColors.navyBackground,
        elevation: 0,
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Available to Spend',
              style: TextStyle(fontWeight: FontWeight.w900, fontSize: 16, color: MoMoColors.textPrimary),
            ),
            Text(
              'MoMo Credit Line & Overdraft',
              style: TextStyle(fontSize: 11, color: MoMoColors.textSecondary),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.qr_code_scanner_rounded, color: MoMoColors.yellow),
            onPressed: () => _openSpendSheet(context, category: CreditPurchaseCategory.spazaInformal),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 1. Available to Spend Hero Card
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    tier.primaryColor.withOpacity(0.25),
                    MoMoColors.cardNavy,
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: tier.primaryColor.withOpacity(0.5)),
                boxShadow: [
                  BoxShadow(
                    color: tier.primaryColor.withOpacity(0.12),
                    blurRadius: 20,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: tier.primaryColor.withOpacity(0.2),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Icon(Icons.shopping_bag_rounded, color: tier.primaryColor, size: 20),
                          ),
                          const SizedBox(width: 10),
                          Text(
                            'Ready in Wallet',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: tier.primaryColor,
                            ),
                          ),
                        ],
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                        decoration: BoxDecoration(
                          color: tier.primaryColor.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          '${tier.name} Tier',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w900,
                            color: tier.primaryColor,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Available to Spend',
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: MoMoColors.textSecondary),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _currencyFormat.format(available),
                    style: const TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.w900,
                      color: MoMoColors.textPrimary,
                      letterSpacing: -0.8,
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Progress Bar of Credit Utilized
                  ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: LinearProgressIndicator(
                      value: totalLimit > 0 ? (available / totalLimit).clamp(0.0, 1.0) : 0.0,
                      backgroundColor: MoMoColors.surfaceLight,
                      valueColor: AlwaysStoppedAnimation<Color>(tier.primaryColor),
                      minHeight: 6,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Flexible(
                        child: Text(
                          'Total Approved: ${_currencyFormat.format(totalLimit)}',
                          style: const TextStyle(fontSize: 11, color: MoMoColors.textMuted),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Flexible(
                        child: Text(
                          'Spent: ${_currencyFormat.format(used)}',
                          style: const TextStyle(fontSize: 11, color: MoMoColors.textMuted),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  const Divider(color: MoMoColors.borderSubtle, height: 1),
                  const SizedBox(height: 12),

                  // Explanation
                  const Row(
                    children: [
                      Icon(Icons.info_outline_rounded, size: 14, color: MoMoColors.yellow),
                      SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          'Not a cash loan. Spend directly at local Spazas, shops & utility bills with 0% interest for 14 days.',
                          style: TextStyle(fontSize: 11, color: MoMoColors.textSecondary, height: 1.3),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // 2. MoCredit Tiered Advances Catalog
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'MoCredit Tiered Advances',
                      style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: MoMoColors.textPrimary),
                    ),
                    SizedBox(height: 2),
                    Text(
                      'Airtime, MoMo Move & Merchant Financing',
                      style: TextStyle(fontSize: 11, color: MoMoColors.textSecondary),
                    ),
                  ],
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: tier.primaryColor.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    tier.name,
                    style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: tier.primaryColor),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            ...LoanProductDef.allProducts.map((product) {
              final bool isUnlocked = (product.requiredTier == TierType.start) ||
                  (product.requiredTier == TierType.grow && (tier.type == TierType.grow || tier.type == TierType.thrive || tier.type == TierType.prime)) ||
                  (product.requiredTier == TierType.thrive && (tier.type == TierType.thrive || tier.type == TierType.prime)) ||
                  (product.requiredTier == TierType.prime && tier.type == TierType.prime);

              return GestureDetector(
                onTap: () => ProductAdvanceSheet.show(context, product),
                child: Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: MoMoColors.cardNavy,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: isUnlocked ? product.themeColor.withOpacity(0.35) : MoMoColors.borderSubtle,
                    ),
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: isUnlocked ? product.themeColor.withOpacity(0.15) : MoMoColors.surfaceLight,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(
                          product.icon,
                          color: isUnlocked ? product.themeColor : MoMoColors.textMuted,
                          size: 22,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Text(
                                  product.title,
                                  style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: MoMoColors.textPrimary),
                                ),
                                const SizedBox(width: 6),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                                  decoration: BoxDecoration(
                                    color: product.themeColor.withOpacity(0.15),
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                  child: Text(
                                    product.categoryTag,
                                    style: TextStyle(fontSize: 9, fontWeight: FontWeight.w800, color: product.themeColor),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 2),
                            Text(
                              product.description,
                              style: const TextStyle(fontSize: 11, color: MoMoColors.textSecondary),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Up to ${_currencyFormat.format(product.maxAmount)} • ${product.fulfilmentNote}',
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                color: isUnlocked ? MoMoColors.yellow : MoMoColors.textMuted,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Icon(
                        isUnlocked ? Icons.chevron_right_rounded : Icons.lock_outline_rounded,
                        color: isUnlocked ? product.themeColor : MoMoColors.textMuted,
                        size: 20,
                      ),
                    ],
                  ),
                ),
              );
            }),

            const SizedBox(height: 20),

            // 3. Spending Shortcuts Grid
            const Text(
              'Spend Your Credit Limit',
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: MoMoColors.textPrimary),
            ),
            const SizedBox(height: 10),

            Row(
              children: [
                Expanded(
                  child: _buildSpendCategoryTile(
                    icon: Icons.storefront_rounded,
                    title: 'Spaza & Kasi Shops',
                    subtitle: 'Local Township QR',
                    color: const Color(0xFFF97316),
                    onTap: () => _openSpendSheet(context, category: CreditPurchaseCategory.spazaInformal),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _buildSpendCategoryTile(
                    icon: Icons.bolt_rounded,
                    title: 'Eskom & Bills',
                    subtitle: 'Power & Water Overdraft',
                    color: const Color(0xFFFFCC00),
                    onTap: () => _openSpendSheet(context, category: CreditPurchaseCategory.utilitiesBills),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: _buildSpendCategoryTile(
                    icon: Icons.shopping_basket_rounded,
                    title: 'Supermarket Groceries',
                    subtitle: 'Shoprite, Boxer & Spar',
                    color: const Color(0xFF10B981),
                    onTap: () => _openSpendSheet(context, category: CreditPurchaseCategory.groceriesRetail),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _buildSpendCategoryTile(
                    icon: Icons.cell_tower_rounded,
                    title: 'MTN Airtime & Data',
                    subtitle: 'Instant Yello Recharge',
                    color: const Color(0xFF3B82F6),
                    onTap: () => _openSpendSheet(context, category: CreditPurchaseCategory.airtimeData),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // 3. Active Purchases on Credit
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Flexible(
                  child: Text(
                    'Active Credit Purchases',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: MoMoColors.textPrimary),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: 8),
                if (creditPurchases.any((p) => !p.isRepaid))
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: MoMoColors.yellow.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      '${creditPurchases.where((p) => !p.isRepaid).length} Active',
                      style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: MoMoColors.yellow),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 10),

            if (creditPurchases.isEmpty || !creditPurchases.any((p) => !p.isRepaid))
              Container(
                padding: const EdgeInsets.all(20),
                decoration: MoMoTheme.cardDecoration(color: MoMoColors.cardNavy),
                child: const Center(
                  child: Column(
                    children: [
                      Icon(Icons.check_circle_outline_rounded, color: MoMoColors.success, size: 32),
                      SizedBox(height: 8),
                      Text(
                        'No Outstanding Credit Balance',
                        style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13, color: MoMoColors.textPrimary),
                      ),
                      SizedBox(height: 4),
                      Text(
                        'All previous purchases have been settled on time.',
                        style: TextStyle(fontSize: 11, color: MoMoColors.textSecondary),
                      ),
                    ],
                  ),
                ),
              )
            else
              ...creditPurchases.where((p) => !p.isRepaid).map((purchase) {
                return Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: MoMoColors.cardNavy,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: purchase.category.color.withOpacity(0.35)),
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: purchase.category.color.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(purchase.category.icon, color: purchase.category.color, size: 22),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              purchase.merchantOrItemName,
                              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: MoMoColors.textPrimary),
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Due ${purchase.formattedDueDate} • ${purchase.tenure.title}',
                              style: const TextStyle(fontSize: 11, color: MoMoColors.textSecondary),
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              purchase.formattedTotalRepayable,
                              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w900, color: MoMoColors.yellow),
                            ),
                          ],
                        ),
                      ),
                      ElevatedButton(
                        onPressed: () => _handleRepay(context, purchase.id, purchase.merchantOrItemName, purchase.totalRepayable),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: MoMoColors.yellow,
                          foregroundColor: MoMoColors.textDark,
                          elevation: 0,
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                        ),
                        child: const Text('Settle', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800)),
                      ),
                    ],
                  ),
                );
              }),

            const SizedBox(height: 24),

            // 4. How MoMo Available to Spend Works
            Container(
              padding: const EdgeInsets.all(16),
              decoration: MoMoTheme.cardDecoration(color: MoMoColors.cardNavy),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'How "Available to Spend" Works',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: MoMoColors.textPrimary),
                  ),
                  const SizedBox(height: 12),
                  _buildHowItWorksStep('1', 'Your Score Unlocks Limit', 'Higher credit score automatically increases your available spending limit up to R15,000.'),
                  const SizedBox(height: 10),
                  _buildHowItWorksStep('2', 'Spend Directly in Wallet', 'Scan to pay at Spazas or checkout retail bills without waiting for loan approvals.'),
                  const SizedBox(height: 10),
                  _buildHowItWorksStep('3', '0% Interest for 14 Days', 'Pay back within 14 days with zero extra fees, or split into flexible monthly payments.'),
                  const SizedBox(height: 10),
                  _buildHowItWorksStep('4', 'Boost Your MOCREDIT Score', 'Every on-time settlement builds your score and unlocks higher limits and cashback.'),
                ],
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildSpendCategoryTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: MoMoColors.cardNavy,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: MoMoColors.borderSubtle),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: color.withOpacity(0.15),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: color, size: 20),
            ),
            const SizedBox(height: 10),
            Text(
              title,
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: MoMoColors.textPrimary),
            ),
            const SizedBox(height: 2),
            Text(
              subtitle,
              style: const TextStyle(fontSize: 10, color: MoMoColors.textSecondary),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHowItWorksStep(String stepNumber, String title, String body) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CircleAvatar(
          radius: 10,
          backgroundColor: MoMoColors.yellow,
          child: Text(
            stepNumber,
            style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w900, color: MoMoColors.textDark),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: MoMoColors.textPrimary)),
              const SizedBox(height: 2),
              Text(body, style: const TextStyle(fontSize: 11, color: MoMoColors.textSecondary, height: 1.3)),
            ],
          ),
        ),
      ],
    );
  }
}
