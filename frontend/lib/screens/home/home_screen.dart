import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../theme/momo_theme.dart';
import '../../services/sandbox_partner_service.dart';
import '../../state/app_state.dart';
import '../../widgets/clear_score_circle_hero.dart';
import '../../widgets/ai_advisor_home_banner.dart';
import '../../widgets/buy_with_credit_sheet.dart';
import '../../models/credit_purchase_model.dart';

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
            const SizedBox(height: 8),
            const Text('Deposit funds from your linked bank account into your MoMo Wallet.', style: TextStyle(fontSize: 12, color: MoMoColors.textSecondary)),
            const SizedBox(height: 16),
            TextField(
              controller: amountController,
              keyboardType: TextInputType.number,
              style: const TextStyle(color: MoMoColors.textPrimary, fontSize: 24, fontWeight: FontWeight.w800),
              decoration: InputDecoration(
                prefixText: 'R ',
                prefixStyle: const TextStyle(color: MoMoColors.yellow, fontSize: 24, fontWeight: FontWeight.w800),
                filled: true,
                fillColor: MoMoColors.surfaceLight,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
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
                    final appState = AppScope.of(context);
                    appState.depositCashIn(amt);
                    Navigator.pop(ctx);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Successfully deposited R ${amt.toStringAsFixed(2)} to MoMo Wallet!'),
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
                    child: const Text('Send MoMo Transfer', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 14)),
                  ),
                ),
              ],
            ),
          );
        },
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
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20, color: MoMoColors.textPrimary),
          onPressed: () {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Exiting MoCredit Mini-App...')),
            );
          },
        ),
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
            const Text(
              'Credit Builder',
              style: TextStyle(
                color: MoMoColors.textPrimary,
                fontWeight: FontWeight.w900,
                fontSize: 16,
                letterSpacing: 0.2,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_none_rounded, color: MoMoColors.textPrimary),
            onPressed: () {},
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 16),

              // 1. MoMo Wallet Balance Card (Must be first at the top)
              Container(
                decoration: MoMoTheme.walletCardDecoration,
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            const Text(
                              'Available Wallet Balance',
                              style: TextStyle(fontSize: 13, color: MoMoColors.textDark, fontWeight: FontWeight.w600),
                            ),
                            const SizedBox(width: 8),
                            GestureDetector(
                              onTap: () => setState(() => _isBalanceVisible = !_isBalanceVisible),
                              child: Icon(
                                _isBalanceVisible ? Icons.visibility_off_rounded : Icons.visibility_rounded,
                                color: MoMoColors.textDark.withOpacity(0.6),
                                size: 18,
                              ),
                            ),
                          ],
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: MoMoColors.textDark.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Text('MoMo Pay', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: MoMoColors.textDark)),
                        )
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _isBalanceVisible ? currencyFormat.format(user.walletBalance) : 'R •••••',
                      style: const TextStyle(fontSize: 32, fontWeight: FontWeight.w900, color: MoMoColors.textDark, letterSpacing: -1.0),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: () => _showCashInModal(context),
                            icon: const Icon(Icons.add_circle_outline_rounded, size: 18),
                            label: const Text('Cash-In', style: TextStyle(fontWeight: FontWeight.w800)),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: MoMoColors.textDark,
                              foregroundColor: MoMoColors.yellow,
                              elevation: 0,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                              padding: const EdgeInsets.symmetric(vertical: 12),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: () => _showSendMoneyModal(context),
                            icon: const Icon(Icons.send_rounded, size: 18),
                            label: const Text('Send', style: TextStyle(fontWeight: FontWeight.w800)),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: MoMoColors.textDark.withOpacity(0.1),
                              foregroundColor: MoMoColors.textDark,
                              elevation: 0,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                              padding: const EdgeInsets.symmetric(vertical: 12),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              
              // 1b. Credit Wallet Balance Card
              Container(
                decoration: MoMoTheme.cardDecoration(color: MoMoColors.cardNavy),
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Available Credit Facility',
                          style: TextStyle(fontSize: 13, color: MoMoColors.textSecondary, fontWeight: FontWeight.w600),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: MoMoColors.yellow.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: MoMoColors.yellow.withValues(alpha: 0.4)),
                          ),
                          child: const Text('MoCredit', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: MoMoColors.yellow)),
                        )
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _isBalanceVisible ? currencyFormat.format(appState.availableCreditLimit) : 'R •••••',
                      style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w900, color: MoMoColors.textPrimary, letterSpacing: -1.0),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: () => widget.onNavigateToTab?.call(1),
                            icon: const Icon(Icons.account_balance_wallet_rounded, size: 18),
                            label: const Text('Get Advance', style: TextStyle(fontWeight: FontWeight.w800)),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: MoMoColors.yellow,
                              foregroundColor: MoMoColors.textDark,
                              elevation: 0,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                              padding: const EdgeInsets.symmetric(vertical: 12),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: () => widget.onNavigateToTab?.call(2),
                            icon: const Icon(Icons.shopping_bag_rounded, size: 18),
                            label: const Text('Pay with Credit', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13)),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: MoMoColors.surfaceLight,
                              foregroundColor: MoMoColors.textPrimary,
                              elevation: 0,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                              padding: const EdgeInsets.symmetric(vertical: 12),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // 2. Partner Credit Access (Bigger boxes, directly after wallet)
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Partner Credit Access',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900, color: MoMoColors.textPrimary),
                  ),
                  TextButton(
                    onPressed: () => widget.onNavigateToTab?.call(2), // Marketplace tab
                    child: const Text('View All >', style: TextStyle(color: MoMoColors.yellow, fontSize: 13, fontWeight: FontWeight.w800)),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2, // 2x2 grid for bigger boxes
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: 1.1, // Adjust height
                ),
                itemCount: 4, // Show first 4
                itemBuilder: (context, index) {
                  final offer = SandboxPartnerService.getOffers()[index];
                  final isUnlocked = score >= offer.requiredScore;
                  
                  return GestureDetector(
                    onTap: () {
                      if (!isUnlocked) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('Reach ${offer.requiredScore} points to unlock ${offer.partnerName}.')),
                        );
                        return;
                      }
                      widget.onNavigateToTab?.call(2); // Go to marketplace
                    },
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: MoMoTheme.cardDecoration(color: MoMoColors.cardNavy),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: ColorFiltered(
                              colorFilter: isUnlocked 
                                  ? const ColorFilter.mode(Colors.transparent, BlendMode.multiply)
                                  : const ColorFilter.matrix(<double>[
                                      0.2126, 0.7152, 0.0722, 0, 0,
                                      0.2126, 0.7152, 0.0722, 0, 0,
                                      0.2126, 0.7152, 0.0722, 0, 0,
                                      0,      0,      0,      1, 0,
                                    ]),
                              child: Image.network(
                                'https://img.logo.dev/${offer.domain}?token=pk_KTWVOCImTdGSfmRgexKG7g',
                                width: 42,
                                height: 42,
                                fit: BoxFit.contain,
                                errorBuilder: (context, error, stackTrace) => Icon(offer.iconData, color: isUnlocked ? offer.brandColor : Colors.grey, size: 32),
                              ),
                            ),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            offer.partnerName,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w800,
                              color: isUnlocked ? MoMoColors.textPrimary : MoMoColors.textSecondary,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            isUnlocked ? 'Unlocked' : 'Requires ${offer.requiredScore}',
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                              color: isUnlocked ? MoMoColors.success : MoMoColors.textMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(height: 24),

              // 3. MOCREDIT ClearScore-Style Hero Circle Dial
              const Text(
                'Your Credit Identity',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900, color: MoMoColors.textPrimary),
              ),
              const SizedBox(height: 10),
              const ClearScoreCircleHero(),
              const SizedBox(height: 16),

              // 4. MoMo AI Financial Advisor Banner
              const AiAdvisorHomeBanner(),
              const SizedBox(height: 24),

              // 5. Recent Activity
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Recent Activity',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: MoMoColors.textPrimary),
                  ),
                  TextButton(
                    onPressed: () {
                      showModalBottomSheet(
                        context: context,
                        isScrollControlled: true,
                        backgroundColor: Colors.transparent,
                        builder: (ctx) {
                          return Container(
                            height: MediaQuery.of(ctx).size.height * 0.85,
                            padding: const EdgeInsets.only(left: 20, right: 20, top: 20),
                            decoration: const BoxDecoration(
                              color: MoMoColors.navyBackground,
                              borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    const Text('All Transactions', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: MoMoColors.textPrimary)),
                                    IconButton(icon: const Icon(Icons.close, color: MoMoColors.textSecondary), onPressed: () => Navigator.pop(ctx)),
                                  ],
                                ),
                                const SizedBox(height: 16),
                                Expanded(
                                  child: ListView.builder(
                                    itemCount: appState.transactions.length,
                                    itemBuilder: (context, index) {
                                      final tx = appState.transactions[index];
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
                                    },
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      );
                    },
                    child: const Text('See All >', style: TextStyle(color: MoMoColors.yellow, fontSize: 13, fontWeight: FontWeight.w800)),
                  ),
                ],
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
              const SizedBox(height: 30),
            ],
          ),
        ),
      ),
    );
  }
}
