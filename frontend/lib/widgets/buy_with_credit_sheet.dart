import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../theme/momo_theme.dart';
import '../state/app_state.dart';
import '../models/credit_purchase_model.dart';

class BuyWithCreditSheet extends StatefulWidget {
  final String? initialMerchant;
  final CreditPurchaseCategory? initialCategory;
  final double? initialAmount;

  const BuyWithCreditSheet({
    super.key,
    this.initialMerchant,
    this.initialCategory,
    this.initialAmount,
  });

  static void show(
    BuildContext context, {
    String? initialMerchant,
    CreditPurchaseCategory? initialCategory,
    double? initialAmount,
  }) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => BuyWithCreditSheet(
        initialMerchant: initialMerchant,
        initialCategory: initialCategory,
        initialAmount: initialAmount,
      ),
    );
  }

  @override
  State<BuyWithCreditSheet> createState() => _BuyWithCreditSheetState();
}

class _BuyWithCreditSheetState extends State<BuyWithCreditSheet> {
  final _currencyFormat = NumberFormat.currency(locale: 'en_ZA', symbol: 'R ');
  late CreditPurchaseCategory _selectedCategory;
  late TextEditingController _merchantController;
  late TextEditingController _amountController;
  CreditRepaymentTenure _selectedTenure = CreditRepaymentTenure.fourteenDaysZeroPercent;
  double _amount = 250.0;
  bool _isProcessing = false;

  final Map<CreditPurchaseCategory, List<String>> _merchantPresets = {
    CreditPurchaseCategory.spazaInformal: [
      "Sipho's Corner Spaza (Diepsloot)",
      "Mama Nomsa Fresh Veggies (Soweto)",
      "Gomora Kasi Carwash & Kiosk",
      "Khayelitsha Community Butchery",
    ],
    CreditPurchaseCategory.groceriesRetail: [
      "Shoprite Checkers (Jabulani Mall)",
      "Pick n Pay Express",
      "Boxer Superstores",
      "Spar Township Market",
    ],
    CreditPurchaseCategory.utilitiesBills: [
      "Eskom Prepaid Electricity",
      "City of Johannesburg Water",
      "DSTV South Africa",
    ],
    CreditPurchaseCategory.airtimeData: [
      "MTN 5GB 30-Day Yello Data",
      "MTN R150 Airtime & Voice Voucher",
      "MTN Everyday WhatsApp 2GB",
    ],
    CreditPurchaseCategory.healthPharmacy: [
      "Dis-Chem Express",
      "Clicks Pharmacy",
      "Local Township Health Clinic",
    ],
  };

  @override
  void initState() {
    super.initState();
    _selectedCategory = widget.initialCategory ?? CreditPurchaseCategory.spazaInformal;
    _amount = widget.initialAmount ?? 250.0;
    _merchantController = TextEditingController(
      text: widget.initialMerchant ?? _merchantPresets[_selectedCategory]!.first,
    );
    _amountController = TextEditingController(text: _amount.toStringAsFixed(0));
  }

  @override
  void dispose() {
    _merchantController.dispose();
    _amountController.dispose();
    super.dispose();
  }

  void _onCategoryChanged(CreditPurchaseCategory category) {
    setState(() {
      _selectedCategory = category;
      _merchantController.text = _merchantPresets[category]!.first;
    });
  }

  void _onAmountSelected(double val) {
    setState(() {
      _amount = val;
      _amountController.text = val.toStringAsFixed(0);
    });
  }

  void _executeCreditPurchase(AppState appState) {
    final parsed = double.tryParse(_amountController.text.trim()) ?? 0.0;
    if (parsed <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter a valid amount'),
          backgroundColor: MoMoColors.error,
        ),
      );
      return;
    }

    if (parsed > appState.availableCreditLimit) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Amount exceeds available credit limit of ${_currencyFormat.format(appState.availableCreditLimit)}',
          ),
          backgroundColor: MoMoColors.error,
        ),
      );
      return;
    }

    final merchant = _merchantController.text.trim().isEmpty
        ? 'Local Merchant'
        : _merchantController.text.trim();

    setState(() => _isProcessing = true);

    Future.delayed(const Duration(milliseconds: 600), () {
      if (!mounted) return;
      final success = appState.buyWithCredit(
        merchantOrItemName: merchant,
        category: _selectedCategory,
        amount: parsed,
        tenure: _selectedTenure,
      );

      setState(() => _isProcessing = false);

      if (success) {
        Navigator.of(context).pop();
        _showSuccessReceipt(context, merchant, parsed, _selectedTenure);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Unable to process credit purchase. Please check limits.'),
            backgroundColor: MoMoColors.error,
          ),
        );
      }
    });
  }

  void _showSuccessReceipt(
    BuildContext context,
    String merchant,
    double amount,
    CreditRepaymentTenure tenure,
  ) {
    final fee = amount * tenure.feePercentage;
    final total = amount + fee;
    final dueDate = DateTime.now().add(Duration(days: tenure.durationDays));

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: MoMoColors.cardNavy,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        contentPadding: const EdgeInsets.all(24),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: const BoxDecoration(
                color: Color(0xFF10B981),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.check_rounded, color: Colors.white, size: 36),
            ),
            const SizedBox(height: 16),
            const Text(
              'Purchase Approved on Credit!',
              style: TextStyle(
                color: MoMoColors.textPrimary,
                fontSize: 18,
                fontWeight: FontWeight.w800,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              'Your MoMo Credit was successfully used at $merchant.',
              style: const TextStyle(color: MoMoColors.textSecondary, fontSize: 13),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: MoMoColors.navyBackground,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: MoMoColors.borderSubtle),
              ),
              child: Column(
                children: [
                  _receiptRow('Amount Charged', _currencyFormat.format(amount)),
                  const SizedBox(height: 6),
                  _receiptRow('Repayment Plan', tenure.title),
                  const SizedBox(height: 6),
                  _receiptRow('Total Due', _currencyFormat.format(total), isHighlight: true),
                  const SizedBox(height: 6),
                  _receiptRow('Due Date', DateFormat('dd MMM yyyy').format(dueDate)),
                  const Divider(color: MoMoColors.borderSubtle, height: 16),
                  Row(
                    children: [
                      const Icon(Icons.star_rounded, color: MoMoColors.yellow, size: 16),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          '+15 Points on on-time settlement',
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: MoMoColors.yellow,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: MoMoColors.yellow,
                  foregroundColor: MoMoColors.textDark,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                onPressed: () => Navigator.of(ctx).pop(),
                child: const Text(
                  'Done & View Wallet',
                  style: TextStyle(fontWeight: FontWeight.w800, fontSize: 14),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _receiptRow(String label, String value, {bool isHighlight = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(color: MoMoColors.textSecondary, fontSize: 12)),
        Flexible(
          child: Text(
            value,
            style: TextStyle(
              color: isHighlight ? MoMoColors.yellow : MoMoColors.textPrimary,
              fontWeight: isHighlight ? FontWeight.w800 : FontWeight.w600,
              fontSize: 12,
            ),
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final appState = AppScope.of(context);
    final available = appState.availableCreditLimit;
    final totalLimit = appState.totalCreditLimit;
    final tier = appState.currentTier;

    final parsedAmount = double.tryParse(_amountController.text.trim()) ?? _amount;
    final fee = parsedAmount * _selectedTenure.feePercentage;
    final totalRepayable = parsedAmount + fee;
    final dueDate = DateTime.now().add(Duration(days: _selectedTenure.durationDays));

    return Container(
      height: MediaQuery.of(context).size.height * 0.88,
      decoration: const BoxDecoration(
        color: MoMoColors.cardNavy,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        children: [
          // Drag Handle
          Center(
            child: Container(
              margin: const EdgeInsets.only(top: 12, bottom: 8),
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: MoMoColors.borderSubtle,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),

          // Header
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: MoMoColors.yellow.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(
                        Icons.shopping_cart_checkout_rounded,
                        color: MoMoColors.yellow,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Buy Using MoMo Credit',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            color: MoMoColors.textPrimary,
                          ),
                        ),
                        Text(
                          'Buy Now, Pay Later (BNPL) at local shops & bills',
                          style: const TextStyle(fontSize: 11, color: MoMoColors.textSecondary),
                        ),
                      ],
                    ),
                  ],
                ),
                IconButton(
                  icon: const Icon(Icons.close_rounded, color: MoMoColors.textSecondary, size: 20),
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ],
            ),
          ),

          const Divider(color: MoMoColors.borderSubtle, height: 1),

          // Scrollable Body
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 1. Available Credit Limit Card
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          tier.primaryColor.withOpacity(0.20),
                          MoMoColors.navyBackground,
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: tier.primaryColor.withOpacity(0.4)),
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: tier.primaryColor.withOpacity(0.15),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(Icons.credit_card_rounded, color: tier.primaryColor, size: 24),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  const Text(
                                    'Available Credit Limit',
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                      color: MoMoColors.textSecondary,
                                    ),
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                    decoration: BoxDecoration(
                                      color: tier.primaryColor.withOpacity(0.2),
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    child: Text(
                                      '${tier.name} Tier',
                                      style: TextStyle(
                                        fontSize: 10,
                                        fontWeight: FontWeight.w800,
                                        color: tier.primaryColor,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Text(
                                _currencyFormat.format(available),
                                style: const TextStyle(
                                  fontSize: 22,
                                  fontWeight: FontWeight.w900,
                                  color: MoMoColors.textPrimary,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'Total Approved Limit: ${_currencyFormat.format(totalLimit)}',
                                style: const TextStyle(fontSize: 11, color: MoMoColors.textMuted),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),

                  // 2. Select Category
                  const Text(
                    'Select Purchase Category',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: MoMoColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 10),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: CreditPurchaseCategory.values.map((cat) {
                        final isSelected = _selectedCategory == cat;
                        return Padding(
                          padding: const EdgeInsets.only(right: 8.0),
                          child: ChoiceChip(
                            avatar: Icon(
                              cat.icon,
                              size: 14,
                              color: isSelected ? MoMoColors.textDark : cat.color,
                            ),
                            label: Text(cat.label),
                            selected: isSelected,
                            selectedColor: MoMoColors.yellow,
                            backgroundColor: MoMoColors.navyBackground,
                            labelStyle: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: isSelected ? MoMoColors.textDark : MoMoColors.textSecondary,
                            ),
                            side: BorderSide(
                              color: isSelected ? MoMoColors.yellow : MoMoColors.borderSubtle,
                            ),
                            onSelected: (_) => _onCategoryChanged(cat),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                  const SizedBox(height: 18),

                  // 3. Merchant / Item Name
                  const Text(
                    'Merchant / Store / Service Name',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: MoMoColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _merchantController,
                    style: const TextStyle(color: MoMoColors.textPrimary, fontSize: 13),
                    decoration: InputDecoration(
                      filled: true,
                      fillColor: MoMoColors.navyBackground,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: MoMoColors.borderSubtle),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: MoMoColors.borderSubtle),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: MoMoColors.yellow),
                      ),
                      prefixIcon: const Icon(Icons.storefront_rounded, color: MoMoColors.yellow, size: 18),
                      hintText: 'e.g. Sipho Spaza or Shoprite',
                      hintStyle: const TextStyle(color: MoMoColors.textMuted, fontSize: 12),
                    ),
                  ),
                  const SizedBox(height: 8),
                  // Preset Merchant Chips
                  Wrap(
                    spacing: 6,
                    runSpacing: 4,
                    children: (_merchantPresets[_selectedCategory] ?? []).map((merchant) {
                      return ActionChip(
                        label: Text(
                          merchant,
                          style: const TextStyle(fontSize: 10, color: MoMoColors.textSecondary),
                        ),
                        backgroundColor: MoMoColors.navyBackground,
                        side: const BorderSide(color: MoMoColors.borderSubtle),
                        onPressed: () {
                          setState(() => _merchantController.text = merchant);
                        },
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 20),

                  // 4. Amount Section
                  const Text(
                    'Purchase Amount (ZAR)',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: MoMoColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _amountController,
                    keyboardType: TextInputType.number,
                    style: const TextStyle(
                      color: MoMoColors.textPrimary,
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                    ),
                    onChanged: (val) {
                      setState(() {
                        _amount = double.tryParse(val) ?? 0.0;
                      });
                    },
                    decoration: InputDecoration(
                      filled: true,
                      fillColor: MoMoColors.navyBackground,
                      prefixText: 'R ',
                      prefixStyle: const TextStyle(
                        color: MoMoColors.yellow,
                        fontWeight: FontWeight.w800,
                        fontSize: 16,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: MoMoColors.borderSubtle),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  // Preset Amount Chips
                  Row(
                    children: [50.0, 100.0, 250.0, 500.0, 1000.0].map((val) {
                      final isSelected = (_amount - val).abs() < 0.01;
                      return Expanded(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 2.0),
                          child: GestureDetector(
                            onTap: () => _onAmountSelected(val),
                            child: Container(
                              padding: const EdgeInsets.symmetric(vertical: 8),
                              decoration: BoxDecoration(
                                color: isSelected ? MoMoColors.yellow : MoMoColors.navyBackground,
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(
                                  color: isSelected ? MoMoColors.yellow : MoMoColors.borderSubtle,
                                ),
                              ),
                              child: Center(
                                child: Text(
                                  'R${val.toInt()}',
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w800,
                                    color: isSelected ? MoMoColors.textDark : MoMoColors.textPrimary,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 22),

                  // 5. Repayment Plan Selector
                  const Text(
                    'Choose Repayment Plan',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: MoMoColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 10),
                  ...CreditRepaymentTenure.values.map((tenure) {
                    final isSelected = _selectedTenure == tenure;
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 8.0),
                      child: GestureDetector(
                        onTap: () => setState(() => _selectedTenure = tenure),
                        child: Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? MoMoColors.yellow.withOpacity(0.08)
                                : MoMoColors.navyBackground,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: isSelected ? MoMoColors.yellow : MoMoColors.borderSubtle,
                              width: isSelected ? 1.5 : 1.0,
                            ),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                isSelected ? Icons.radio_button_checked : Icons.radio_button_off,
                                color: isSelected ? MoMoColors.yellow : MoMoColors.textMuted,
                                size: 18,
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      tenure.title,
                                      style: TextStyle(
                                        color: isSelected ? MoMoColors.yellow : MoMoColors.textPrimary,
                                        fontWeight: FontWeight.w700,
                                        fontSize: 13,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      tenure.subtitle,
                                      style: const TextStyle(
                                        color: MoMoColors.textSecondary,
                                        fontSize: 11,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  }),
                  const SizedBox(height: 16),

                  // 6. Summary Breakdown Box
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: MoMoColors.navyBackground,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: MoMoColors.borderSubtle),
                    ),
                    child: Column(
                      children: [
                        _receiptRow('Principal Amount', _currencyFormat.format(parsedAmount)),
                        const SizedBox(height: 6),
                        _receiptRow(
                          'Service Fee (${(_selectedTenure.feePercentage * 100).toStringAsFixed(1)}%)',
                          _currencyFormat.format(fee),
                        ),
                        const SizedBox(height: 6),
                        _receiptRow('Due Date', DateFormat('dd MMM yyyy').format(dueDate)),
                        const Divider(color: MoMoColors.borderSubtle, height: 16),
                        _receiptRow(
                          'Total Repayable',
                          _currencyFormat.format(totalRepayable),
                          isHighlight: true,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),

                  // 7. Submit Action Button
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: MoMoColors.yellow,
                        foregroundColor: MoMoColors.textDark,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                        elevation: 4,
                      ),
                      onPressed: _isProcessing ? null : () => _executeCreditPurchase(appState),
                      child: _isProcessing
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: MoMoColors.textDark,
                              ),
                            )
                          : Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Icon(Icons.shopping_cart_checkout_rounded, size: 18),
                                const SizedBox(width: 8),
                                Text(
                                  'Confirm Purchase with Credit (${_currencyFormat.format(parsedAmount)})',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w900,
                                    fontSize: 14,
                                  ),
                                ),
                              ],
                            ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
