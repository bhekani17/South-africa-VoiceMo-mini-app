import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../theme/momo_theme.dart';
import '../../state/app_state.dart';
import '../../models/bill_model.dart';
import '../../models/credit_purchase_model.dart';

class BillsScreen extends StatefulWidget {
  const BillsScreen({super.key});

  @override
  State<BillsScreen> createState() => _BillsScreenState();
}

class _BillsScreenState extends State<BillsScreen> {
  void _openPaymentSheet(BuildContext context, BillServiceItem service) {
    final accountController = TextEditingController(text: service.exampleAccount);
    double selectedAmount = service.presetAmounts.first;
    final amountController = TextEditingController(text: selectedAmount.toStringAsFixed(0));
    bool payWithCredit = false;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setModalState) {
          final appState = AppScope.of(context);
          return Container(
            padding: EdgeInsets.only(
              left: 20,
              right: 20,
              top: 20,
              bottom: MediaQuery.of(ctx).viewInsets.bottom + 24,
            ),
            decoration: const BoxDecoration(
              color: MoMoColors.cardNavy,
              borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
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
                            color: service.accentColor.withOpacity(0.2),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(service.icon, color: service.accentColor, size: 20),
                        ),
                        const SizedBox(width: 10),
                        Text(
                          service.title,
                          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: MoMoColors.textPrimary),
                        ),
                      ],
                    ),
                    IconButton(
                      icon: const Icon(Icons.close_rounded, color: MoMoColors.textSecondary),
                      onPressed: () => Navigator.pop(ctx),
                    ),
                  ],
                ),
                const SizedBox(height: 14),

                // Account / Meter input
                Text(service.accountPrompt, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: MoMoColors.textSecondary)),
                const SizedBox(height: 6),
                TextField(
                  controller: accountController,
                  style: const TextStyle(color: MoMoColors.textPrimary, fontWeight: FontWeight.w700),
                  decoration: InputDecoration(
                    filled: true,
                    fillColor: MoMoColors.surfaceLight,
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  ),
                ),
                const SizedBox(height: 14),

                // Preset amount pills
                const Text('Select Amount', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: MoMoColors.textSecondary)),
                const SizedBox(height: 8),
                Row(
                  children: service.presetAmounts.map((amt) {
                    final isSelected = selectedAmount == amt;
                    return Expanded(
                      child: GestureDetector(
                        onTap: () {
                          setModalState(() {
                            selectedAmount = amt;
                            amountController.text = amt.toStringAsFixed(0);
                          });
                        },
                        child: Container(
                          margin: const EdgeInsets.symmetric(horizontal: 3),
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          decoration: BoxDecoration(
                            color: isSelected ? MoMoColors.yellow : MoMoColors.surfaceLight,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: isSelected ? MoMoColors.yellow : MoMoColors.borderSubtle),
                          ),
                          child: Text(
                            'R ${amt.toStringAsFixed(0)}',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w800,
                              color: isSelected ? MoMoColors.textDark : MoMoColors.textSecondary,
                            ),
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 14),

                // Custom Amount field
                TextField(
                  controller: amountController,
                  keyboardType: TextInputType.number,
                  onChanged: (val) {
                    final num = double.tryParse(val);
                    if (num != null) {
                      setModalState(() => selectedAmount = num);
                    }
                  },
                  style: const TextStyle(color: MoMoColors.textPrimary, fontSize: 18, fontWeight: FontWeight.w800),
                  decoration: InputDecoration(
                    prefixText: 'R ',
                    prefixStyle: const TextStyle(color: MoMoColors.yellow, fontSize: 18, fontWeight: FontWeight.w800),
                    filled: true,
                    fillColor: MoMoColors.surfaceLight,
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  ),
                ),
                const SizedBox(height: 14),

                // Payment Method Selector
                Row(
                  children: [
                    Expanded(
                      child: GestureDetector(
                        onTap: () => setModalState(() => payWithCredit = false),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 6),
                          decoration: BoxDecoration(
                            color: !payWithCredit ? MoMoColors.yellow.withOpacity(0.15) : MoMoColors.surfaceLight,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: !payWithCredit ? MoMoColors.yellow : MoMoColors.borderSubtle),
                          ),
                          child: Column(
                            children: [
                              const Text('Pay with Wallet', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: MoMoColors.textSecondary)),
                              const SizedBox(height: 2),
                              Text('R ${appState.walletBalance.toStringAsFixed(2)}', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: MoMoColors.textPrimary)),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: GestureDetector(
                        onTap: () => setModalState(() => payWithCredit = true),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 6),
                          decoration: BoxDecoration(
                            color: payWithCredit ? MoMoColors.yellow.withOpacity(0.15) : MoMoColors.surfaceLight,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: payWithCredit ? MoMoColors.yellow : MoMoColors.borderSubtle),
                          ),
                          child: Column(
                            children: [
                              const Text('Pay with MoMo Credit', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: MoMoColors.textSecondary)),
                              const SizedBox(height: 2),
                              Text('R ${appState.availableCreditLimit.toStringAsFixed(2)}', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: payWithCredit ? MoMoColors.yellow : MoMoColors.textPrimary)),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: MoMoColors.success.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.star_rounded, color: MoMoColors.success, size: 16),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          payWithCredit
                              ? 'Pay Later in 14 days (0% interest) & earn +20 points!'
                              : 'Earn +15 MOCREDIT points for paying on time!',
                          style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: MoMoColors.success),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // Pay Button
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton(
                    onPressed: () {
                      final amt = double.tryParse(amountController.text) ?? 0.0;
                      final acct = accountController.text.trim();

                      if (amt > 0 && acct.isNotEmpty) {
                        bool success;
                        if (payWithCredit) {
                          success = AppScope.of(context).payBillWithCredit(
                            service: service,
                            accountOrMeter: acct,
                            amount: amt,
                            tenure: CreditRepaymentTenure.fourteenDaysZeroPercent,
                          );
                        } else {
                          success = AppScope.of(context).payBill(service, acct, amt);
                        }

                        Navigator.pop(ctx);
                        if (success) {
                          _showReceiptDialog(context, service.title, amt, acct);
                        } else {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                payWithCredit
                                    ? 'Insufficient credit limit to pay bill.'
                                    : 'Insufficient wallet balance to pay bill. Please Cash-In.',
                              ),
                              backgroundColor: MoMoColors.error,
                            ),
                          );
                        }
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: MoMoColors.yellow,
                      foregroundColor: MoMoColors.textDark,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    child: Text(
                      payWithCredit
                          ? 'Pay R ${selectedAmount.toStringAsFixed(2)} with MoMo Credit (14 Days)'
                          : 'Pay R ${selectedAmount.toStringAsFixed(2)} with MoMo Wallet',
                      style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 13),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  void _showReceiptDialog(BuildContext context, String serviceTitle, double amount, String account) {
    final appState = AppScope.of(context);
    final lastBill = appState.paidBills.isNotEmpty ? appState.paidBills.first : null;

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: MoMoColors.cardNavy,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: MoMoColors.success.withOpacity(0.15),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.check_circle_rounded, color: MoMoColors.success, size: 44),
            ),
            const SizedBox(height: 14),
            const Text(
              'Payment Successful!',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: MoMoColors.textPrimary),
            ),
            const SizedBox(height: 6),
            Text(
              'R ${amount.toStringAsFixed(2)} paid to $serviceTitle',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 13, color: MoMoColors.textSecondary),
            ),
            if (lastBill?.generatedToken != null) ...[
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: MoMoColors.surfaceLight,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: MoMoColors.yellow.withOpacity(0.5)),
                ),
                child: Column(
                  children: [
                    const Text('Eskom Meter Recharge Token', style: TextStyle(color: MoMoColors.textSecondary, fontSize: 11)),
                    const SizedBox(height: 6),
                    SelectableText(
                      lastBill!.generatedToken!,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w900,
                        color: MoMoColors.yellow,
                        letterSpacing: 2.0,
                      ),
                    ),
                    const SizedBox(height: 8),
                    InkWell(
                      onTap: () {
                        Clipboard.setData(ClipboardData(text: lastBill.generatedToken!));
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Token copied to clipboard!'), backgroundColor: MoMoColors.surfaceLight),
                        );
                      },
                      child: const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.copy_rounded, color: MoMoColors.yellow, size: 14),
                          SizedBox(width: 4),
                          Text('Copy Token', style: TextStyle(color: MoMoColors.yellow, fontSize: 11, fontWeight: FontWeight.w700)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 18),
            SizedBox(
              width: double.infinity,
              height: 44,
              child: ElevatedButton(
                onPressed: () => Navigator.pop(ctx),
                style: ElevatedButton.styleFrom(
                  backgroundColor: MoMoColors.yellow,
                  foregroundColor: MoMoColors.textDark,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
                child: const Text('Done', style: TextStyle(fontWeight: FontWeight.w800)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final appState = AppScope.of(context);
    final paidBills = appState.paidBills;

    return Scaffold(
      backgroundColor: MoMoColors.navyBackground,
      appBar: AppBar(
        backgroundColor: MoMoColors.navyBackground,
        elevation: 0,
        title: const Text(
          'Pay Bills & Services',
          style: TextStyle(fontWeight: FontWeight.w900, fontSize: 16, color: MoMoColors.textPrimary),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Score Bonus Banner
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: MoMoColors.cardNavy,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: MoMoColors.borderSubtle),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: MoMoColors.yellow.withOpacity(0.15),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.receipt_long_rounded, color: MoMoColors.yellow, size: 22),
                  ),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Bill Payment Reliability (5%)',
                          style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: MoMoColors.textPrimary),
                        ),
                        SizedBox(height: 2),
                        Text(
                          'Paying recurring utility bills on MoMo proves budget responsibility and unlocks credit milestones.',
                          style: TextStyle(fontSize: 11, color: MoMoColors.textSecondary),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),

            // Service Categories List
            const Text(
              'Select Utility or Service',
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: MoMoColors.textPrimary),
            ),
            const SizedBox(height: 10),

            ...BillServiceItem.defaultServices.map((service) {
              return Container(
                margin: const EdgeInsets.only(bottom: 10),
                decoration: MoMoTheme.cardDecoration(color: MoMoColors.cardNavy),
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: () => _openPaymentSheet(context, service),
                    borderRadius: BorderRadius.circular(20),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: service.accentColor.withOpacity(0.15),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Icon(service.icon, color: service.accentColor, size: 22),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  service.title,
                                  style: const TextStyle(color: MoMoColors.textPrimary, fontWeight: FontWeight.w800, fontSize: 13),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  service.subtitle,
                                  style: const TextStyle(color: MoMoColors.textSecondary, fontSize: 11),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          ),
                          const Icon(Icons.arrow_forward_ios_rounded, color: MoMoColors.yellow, size: 14),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            }),
            const SizedBox(height: 20),

            // Paid Bills History
            if (paidBills.isNotEmpty) ...[
              const Text(
                'Recent Bill Receipts',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: MoMoColors.textPrimary),
              ),
              const SizedBox(height: 10),
              ...paidBills.map((bill) {
                return Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.all(14),
                  decoration: MoMoTheme.cardDecoration(color: MoMoColors.cardNavy),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            bill.serviceTitle,
                            style: const TextStyle(color: MoMoColors.textPrimary, fontWeight: FontWeight.w700, fontSize: 13),
                          ),
                          Text(
                            'R ${bill.amount.toStringAsFixed(2)}',
                            style: const TextStyle(color: MoMoColors.yellow, fontWeight: FontWeight.w800, fontSize: 13),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Account: ${bill.accountOrMeter}',
                        style: const TextStyle(color: MoMoColors.textSecondary, fontSize: 11),
                      ),
                      if (bill.generatedToken != null) ...[
                        const SizedBox(height: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: MoMoColors.surfaceLight,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            'Token: ${bill.generatedToken}',
                            style: const TextStyle(color: MoMoColors.yellow, fontWeight: FontWeight.w700, fontSize: 11),
                          ),
                        ),
                      ],
                    ],
                  ),
                );
              }),
            ],
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}
