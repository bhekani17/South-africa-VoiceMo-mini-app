import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../theme/momo_theme.dart';
import '../../state/app_state.dart';
import '../../widgets/clear_score_circle_hero.dart';
import '../../widgets/ai_advisor_home_banner.dart';
import '../../widgets/buy_with_credit_sheet.dart';
import '../../models/credit_purchase_model.dart';
import '../advisor/ai_advisor_screen.dart';

class HomeScreen extends StatefulWidget {
  final ValueChanged<int>? onNavigateToTab;

  const HomeScreen({super.key, this.onNavigateToTab});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool _isBalanceVisible = true;
  final currencyFormat = NumberFormat.currency(locale: 'en_ZA', symbol: 'R ', decimalDigits: 2);

  void _showCashInModal(BuildContext context) {
    final amountController = TextEditingController(text: '500');
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        padding: EdgeInsets.only(
          left: 20,
          right: 20,
          top: 20,
          bottom: MediaQuery.of(ctx).viewInsets.bottom + 24,
        ),
        decoration: const BoxDecoration(
          color: MoMoColors.navyBackground,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Cash-In Deposit', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: MoMoColors.textPrimary)),
                IconButton(icon: const Icon(Icons.close, color: MoMoColors.textSecondary), onPressed: () => Navigator.pop(ctx)),
              ],
            ),
            const SizedBox(height: 10),
            const Text('Deposit funds from bank card, agent voucher, or EFT to boost your balance stability score.', style: TextStyle(fontSize: 12, color: MoMoColors.textSecondary)),
            const SizedBox(height: 16),
            TextField(
              controller: amountController,
              keyboardType: TextInputType.number,
              style: const TextStyle(color: MoMoColors.textPrimary, fontSize: 20, fontWeight: FontWeight.w800),
              decoration: InputDecoration(
                prefixText: 'R ',
                prefixStyle: const TextStyle(color: MoMoColors.yellow, fontSize: 20, fontWeight: FontWeight.w800),
                filled: true,
                fillColor: MoMoColors.surfaceLight,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
              ),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: MoMoColors.yellow,
                  foregroundColor: MoMoColors.textDark,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                onPressed: () {
                  final amt = double.tryParse(amountController.text) ?? 0.0;
                  if (amt > 0) {
                    AppScope.of(context).depositCashIn(amt);
                    Navigator.pop(ctx);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Deposited R ${amt.toStringAsFixed(2)} to wallet!'),
                        backgroundColor: MoMoColors.success,
                      ),
                    );
                  }
                },
                child: const Text('Confirm Deposit', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 14)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showSendMoneyModal(BuildContext context) {
    final phoneController = TextEditingController();
    final nameController = TextEditingController();
    final amountController = TextEditingController(text: '150');

    final List<Map<String, String>> demoContacts = [
      {'name': 'Thabo Nkosi', 'phone': '27788033288'},
      {'name': 'Nomsa Dlamini', 'phone': '27761000001'},
      {'name': 'Sipho Mahlangu', 'phone': '27834000001'},
      {'name': 'Zanele Mokoena', 'phone': '27726000001'},
    ];

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (BuildContext context, StateSetter setModalState) {
          return Container(
            padding: EdgeInsets.only(
              left: 20,
              right: 20,
              top: 20,
              bottom: MediaQuery.of(ctx).viewInsets.bottom + 24,
            ),
            decoration: const BoxDecoration(
              color: MoMoColors.navyBackground,
              borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Send Money (P2P)', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: MoMoColors.textPrimary)),
                    IconButton(icon: const Icon(Icons.close, color: MoMoColors.textSecondary), onPressed: () => Navigator.pop(ctx)),
                  ],
                ),
                const SizedBox(height: 8),
                const Text('Zero transaction fees to any MTN MoMo user in South Africa.', style: TextStyle(fontSize: 12, color: MoMoColors.textSecondary)),
                const SizedBox(height: 14),
                
                // Dropdown for Demo Contacts
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  decoration: BoxDecoration(
                    color: MoMoColors.surfaceLight,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      isExpanded: true,
                      hint: const Text('Select a Contact', style: TextStyle(color: MoMoColors.textSecondary)),
                      dropdownColor: MoMoColors.cardNavy,
                      icon: const Icon(Icons.arrow_drop_down, color: MoMoColors.yellow),
                      value: demoContacts.any((c) => c['phone'] == phoneController.text) ? phoneController.text : null,
                      items: demoContacts.map((contact) {
                        return DropdownMenuItem<String>(
                          value: contact['phone'],
                          child: Text(
                            '${contact['name']} - ${contact['phone']}',
                            style: const TextStyle(color: MoMoColors.textPrimary, fontSize: 13, fontWeight: FontWeight.w600),
                          ),
                        );
                      }).toList(),
                      onChanged: (val) {
                        if (val != null) {
                          setModalState(() {
                            final contact = demoContacts.firstWhere((c) => c['phone'] == val);
                            nameController.text = contact['name']!;
                            phoneController.text = contact['phone']!;
                          });
                        }
                      },
                    ),
                  ),
                ),
                const SizedBox(height: 10),

                TextField(
                  controller: nameController,
                  style: const TextStyle(color: MoMoColors.textPrimary, fontWeight: FontWeight.w600),
                  decoration: InputDecoration(
                    hintText: 'Recipient Full Name (e.g. Thabo Molefe)',
                    hintStyle: const TextStyle(color: MoMoColors.textSecondary),
                    filled: true,
                    fillColor: MoMoColors.surfaceLight,
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: phoneController,
                  keyboardType: TextInputType.phone,
                  style: const TextStyle(color: MoMoColors.textPrimary, fontWeight: FontWeight.w600),
                  decoration: InputDecoration(
                    hintText: 'Recipient Phone (+27 82 123 4567)',
                    hintStyle: const TextStyle(color: MoMoColors.textSecondary),
                    filled: true,
                    fillColor: MoMoColors.surfaceLight,
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: amountController,
                  keyboardType: TextInputType.number,
                  style: const TextStyle(color: MoMoColors.textPrimary, fontSize: 18, fontWeight: FontWeight.w800),
                  decoration: InputDecoration(
                    prefixText: 'R ',
                    prefixStyle: const TextStyle(color: MoMoColors.yellow, fontSize: 18, fontWeight: FontWeight.w800),
                    filled: true,
                    fillColor: MoMoColors.surfaceLight,
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
                  ),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: MoMoColors.yellow,
                      foregroundColor: MoMoColors.textDark,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    onPressed: () async {
                      final amt = double.tryParse(amountController.text) ?? 0.0;
                      final recipient = nameController.text.trim();
                      final phone = phoneController.text.trim();

                      if (amt > 0 && recipient.isNotEmpty) {
                        final appState = AppScope.of(context);
                        Navigator.pop(ctx);
                        final success = await appState.sendMoney(amt, phone.isNotEmpty ? phone : '27788033288', recipient);
                        if (!context.mounted) return;
                        if (success) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('Successfully sent R ${amt.toStringAsFixed(2)} to $recipient via MoMo!'),
                              backgroundColor: MoMoColors.success,
                            ),
                          );
                        } else {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Insufficient wallet balance.'),
                              backgroundColor: MoMoColors.error,
                            ),
                          );
                        }
                      }
                    },
                    child: const Text('Send Money Free', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 14)),
                  ),
                ),
              ],
            ),
          );
        }
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final appState = AppScope.of(context);
    final user = appState.currentUser;
    final score = appState.calculatedScore;
    final tier = appState.currentTier;

    return Scaffold(
      backgroundColor: MoMoColors.navyBackground,
      appBar: AppBar(
        backgroundColor: MoMoColors.navyBackground,
        elevation: 0,
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: Image.asset(
                'assets/images/logo.png',
                width: 26,
                height: 26,
                fit: BoxFit.contain,
                errorBuilder: (context, error, stackTrace) => const SizedBox.shrink(),
              ),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: MoMoColors.yellow,
                borderRadius: BorderRadius.circular(6),
              ),
              child: const Text(
                'MOCREDIT',
                style: TextStyle(
                  color: MoMoColors.textDark,
                  fontWeight: FontWeight.w900,
                  fontSize: 13,
                  letterSpacing: 0.8,
                ),
              ),
            ),
          ],
        ),
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 16),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: MoMoColors.navyBackground,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: MoMoColors.borderSubtle),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 8,
                  height: 8,
                  decoration: const BoxDecoration(
                    color: MoMoColors.success,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 6),
                Text(
                  user.ficaTierLabel.split('(').first.trim(),
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: MoMoColors.textPrimary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // User Greeting
            Row(
              children: [
                CircleAvatar(
                  radius: 20,
                  backgroundColor: MoMoColors.yellow,
                  child: Text(
                    user.initials,
                    style: const TextStyle(color: MoMoColors.textDark, fontWeight: FontWeight.w900, fontSize: 14),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Sawubona, ${user.firstName}',
                        style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: MoMoColors.textPrimary),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        user.phoneNumber,
                        style: const TextStyle(fontSize: 12, color: MoMoColors.textSecondary),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // 1. MOCREDIT ClearScore-Style Hero Circle Dial (Featured on Top)
            ClearScoreCircleHero(
              score: score,
              tier: tier,
              scoreBoost: appState.scoreBoostTotal,
              onTap: () => widget.onNavigateToTab?.call(1),
            ),
            const SizedBox(height: 16),

            // 2. MoMo AI Financial Advisor Banner (Kasi & Spaza Insights + Local SA Investments)
            const AiAdvisorHomeBanner(),
            const SizedBox(height: 16),

            // 3. MoMo Wallet Balance Card (yellow gradient = all text dark)
            Container(
              decoration: MoMoTheme.walletCardDecoration,
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Expanded(
                        child: Row(
                          children: [
                            Icon(Icons.account_balance_wallet_rounded, color: MoMoColors.textDark, size: 18),
                            SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'MoMo Wallet Balance',
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: MoMoColors.textDark,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: Colors.black.withOpacity(0.10),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Text(
                          'ZAR • Active',
                          style: TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: MoMoColors.textDark),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        _isBalanceVisible ? currencyFormat.format(appState.walletBalance) : 'R ••••••••',
                        style: const TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.w900,
                          color: MoMoColors.textDark,
                          letterSpacing: -0.5,
                        ),
                      ),
                      IconButton(
                        icon: Icon(
                          _isBalanceVisible ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                          color: MoMoColors.textDark,
                          size: 20,
                        ),
                        onPressed: () => setState(() => _isBalanceVisible = !_isBalanceVisible),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Divider(color: Colors.black.withOpacity(0.12), height: 1),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: () => _showCashInModal(context),
                          icon: const Icon(Icons.add_circle_outline_rounded, size: 16),
                          label: const Text('Cash-In', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800)),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.black.withOpacity(0.15),
                            foregroundColor: MoMoColors.textDark,
                            elevation: 0,
                            padding: const EdgeInsets.symmetric(vertical: 10),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () => _showSendMoneyModal(context),
                          icon: const Icon(Icons.send_rounded, size: 16),
                          label: const Text('Send Money', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: MoMoColors.textDark,
                            side: BorderSide(color: Colors.black.withOpacity(0.20)),
                            padding: const EdgeInsets.symmetric(vertical: 10),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),

            // 1.5. MoMo Credit Purchasing Power Card (BNPL)
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    MoMoColors.yellow.withOpacity(0.18),
                    MoMoColors.cardNavy,
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: MoMoColors.yellow.withOpacity(0.35)),
              ),
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: MoMoColors.yellow.withOpacity(0.2),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: const Icon(
                                Icons.shopping_bag_outlined,
                                color: MoMoColors.yellow,
                                size: 18,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'Available Credit to Buy',
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                      color: MoMoColors.textSecondary,
                                    ),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  Text(
                                    currencyFormat.format(appState.availableCreditLimit),
                                    style: const TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.w900,
                                      color: MoMoColors.textPrimary,
                                    ),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      ElevatedButton(
                        onPressed: () => BuyWithCreditSheet.show(context),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: MoMoColors.yellow,
                          foregroundColor: MoMoColors.textDark,
                          elevation: 0,
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        ),
                        child: const Text(
                          'Buy on Credit',
                          style: TextStyle(fontWeight: FontWeight.w800, fontSize: 12),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      const Icon(Icons.verified_rounded, size: 13, color: MoMoColors.success),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          'Eligible at Spaza shops, Supermarkets & Utility bills (0% for 14 days)',
                          style: const TextStyle(
                            fontSize: 11,
                            color: MoMoColors.textSecondary,
                            fontWeight: FontWeight.w500,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),

            // Quick Services Section
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Everyday Services',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: MoMoColors.textPrimary),
                ),
                TextButton(
                  onPressed: () => widget.onNavigateToTab?.call(3),
                  child: const Text('View All >', style: TextStyle(color: MoMoColors.yellow, fontSize: 12, fontWeight: FontWeight.w700)),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Row(
              children: [
                _buildQuickServiceTile(
                  icon: Icons.shopping_cart_checkout_rounded,
                  title: 'Buy on\nCredit',
                  accentColor: MoMoColors.yellow,
                  onTap: () => BuyWithCreditSheet.show(context),
                ),
                const SizedBox(width: 8),
                _buildQuickServiceTile(
                  icon: Icons.bolt_rounded,
                  title: 'Eskom\nElectricity',
                  accentColor: const Color(0xFFFF9800),
                  onTap: () => widget.onNavigateToTab?.call(3),
                ),
                const SizedBox(width: 8),
                _buildQuickServiceTile(
                  icon: Icons.shopping_bag_outlined,
                  title: 'Spend\nLimit',
                  accentColor: const Color(0xFF10B981),
                  onTap: () => widget.onNavigateToTab?.call(2),
                ),
                const SizedBox(width: 8),
                _buildQuickServiceTile(
                  icon: Icons.qr_code_scanner_rounded,
                  title: 'Scan &\nPay QR',
                  accentColor: const Color(0xFFA855F7),
                  onTap: () => BuyWithCreditSheet.show(
                    context,
                    initialCategory: CreditPurchaseCategory.spazaInformal,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 22),

            // Active Purchases on Credit Section
            if (appState.creditPurchases.any((p) => !p.isRepaid)) ...[
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Flexible(
                    child: Text(
                      'Purchases on Credit (BNPL)',
                      style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: MoMoColors.textPrimary),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: MoMoColors.yellow.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      '${appState.creditPurchases.where((p) => !p.isRepaid).length} Active',
                      style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: MoMoColors.yellow),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              ...appState.creditPurchases.where((p) => !p.isRepaid).map((purchase) {
                return Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: MoMoColors.navyBackground,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: purchase.category.color.withOpacity(0.4)),
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: purchase.category.color.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(purchase.category.icon, color: purchase.category.color, size: 20),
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
                              '${purchase.formattedTotalRepayable} • Due ${purchase.formattedDueDate}',
                              style: const TextStyle(fontSize: 11, color: MoMoColors.textSecondary),
                            ),
                          ],
                        ),
                      ),
                      ElevatedButton(
                        onPressed: () {
                          final success = appState.repayCreditPurchase(purchase.id);
                          if (success) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text('Settled ${purchase.merchantOrItemName}! +${purchase.scorePointsEarned} points awarded!'),
                                backgroundColor: MoMoColors.success,
                              ),
                            );
                          } else {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Insufficient wallet balance to settle credit purchase.'),
                                backgroundColor: MoMoColors.error,
                              ),
                            );
                          }
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: MoMoColors.yellow,
                          foregroundColor: MoMoColors.textDark,
                          elevation: 0,
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                        ),
                        child: const Text('Settle', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800)),
                      ),
                    ],
                  ),
                );
              }),
              const SizedBox(height: 14),
            ],

            // Active Loans or Loan Promo Banner
            if (appState.activeLoans.isNotEmpty) ...[
              const Text(
                'Active Loan',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: MoMoColors.textPrimary),
              ),
              const SizedBox(height: 8),
              ...appState.activeLoans.map((loan) {
                return Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: MoMoColors.navyBackground,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: MoMoColors.yellow.withOpacity(0.4)),
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: MoMoColors.yellow.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(Icons.receipt_rounded, color: MoMoColors.yellow, size: 22),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              loan.title,
                              style: const TextStyle(color: MoMoColors.textPrimary, fontWeight: FontWeight.w800, fontSize: 13),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Due in ${loan.daysRemaining} days • Total R ${loan.totalRepayable.toStringAsFixed(2)}',
                              style: const TextStyle(color: MoMoColors.textSecondary, fontSize: 11),
                            ),
                          ],
                        ),
                      ),
                      ElevatedButton(
                        onPressed: () => widget.onNavigateToTab?.call(2),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: MoMoColors.yellow,
                          foregroundColor: MoMoColors.textDark,
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                        ),
                        child: const Text('Manage', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800)),
                      ),
                    ],
                  ),
                );
              }),
              const SizedBox(height: 12),
            ],

            // Recent Transactions Section
            const Text(
              'Recent Activity',
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: MoMoColors.textPrimary),
            ),
            const SizedBox(height: 10),
            ...appState.transactions.take(5).map((tx) {
              return Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.all(14),
                decoration: MoMoTheme.cardDecoration(color: MoMoColors.cardNavy),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: MoMoColors.surfaceLight,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(tx.icon, color: MoMoColors.yellow, size: 18),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            tx.title,
                            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: MoMoColors.textPrimary),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            tx.subtitle,
                            style: const TextStyle(fontSize: 11, color: MoMoColors.textSecondary),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                    Text(
                      '${tx.isPositive ? '+' : '-'}R ${tx.amount.toStringAsFixed(2)}',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                        color: tx.isPositive ? MoMoColors.success : MoMoColors.textPrimary,
                      ),
                    ),
                  ],
                ),
              );
            }),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickServiceTile({
    required IconData icon,
    required String title,
    required Color accentColor,
    required VoidCallback onTap,
  }) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 6),
          decoration: MoMoTheme.cardDecoration(color: MoMoColors.cardNavy),
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: accentColor.withOpacity(0.15),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: accentColor, size: 20),
              ),
              const SizedBox(height: 8),
              Text(
                title,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: MoMoColors.textPrimary,
                  height: 1.2,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
