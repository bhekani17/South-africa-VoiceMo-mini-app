import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/credit_score_model.dart';
import '../models/loan_offer_model.dart';
import '../state/app_state.dart';
import '../theme/momo_theme.dart';

class ProductAdvanceSheet extends StatefulWidget {
  final LoanProductDef product;

  const ProductAdvanceSheet({
    super.key,
    required this.product,
  });

  static void show(BuildContext context, LoanProductDef product) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => ProductAdvanceSheet(product: product),
    );
  }

  @override
  State<ProductAdvanceSheet> createState() => _ProductAdvanceSheetState();
}

class _ProductAdvanceSheetState extends State<ProductAdvanceSheet> {
  final _currencyFormat = NumberFormat.currency(locale: 'en_ZA', symbol: 'R ');
  late double _selectedAmount;
  int _selectedDays = 14;
  final _recipientPhoneController = TextEditingController();
  final _recipientNameController = TextEditingController();
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _selectedAmount = widget.product.minAmount;
    if (widget.product.fulfilmentMode == FulfilmentMode.transportMerchant) {
      _recipientPhoneController.text = '27839001001';
      _recipientNameController.text = 'Soweto Taxi Assoc (Rank #4)';
    } else if (widget.product.fulfilmentMode == FulfilmentMode.supplierMerchant) {
      _recipientPhoneController.text = '27839002002';
      _recipientNameController.text = widget.product.type == LoanProductType.deviceFinance
          ? 'MTN Certified Tech Hub'
          : 'Metro FMCG Township Wholesaler';
    }
  }

  @override
  void dispose() {
    _recipientPhoneController.dispose();
    _recipientNameController.dispose();
    super.dispose();
  }

  bool _isEligible(TierType currentTier) {
    switch (widget.product.requiredTier) {
      case TierType.start:
        return true;
      case TierType.grow:
        return currentTier == TierType.grow || currentTier == TierType.thrive || currentTier == TierType.prime;
      case TierType.thrive:
        return currentTier == TierType.thrive || currentTier == TierType.prime;
      case TierType.prime:
        return currentTier == TierType.prime;
    }
  }

  Future<void> _handleConfirm(BuildContext context) async {
    setState(() => _isLoading = true);
    final appState = AppScope.of(context);

    try {
      final success = await appState.applyForProductAdvance(
        product: widget.product,
        amount: _selectedAmount,
        days: _selectedDays,
        merchantPhone: _recipientPhoneController.text.trim().isNotEmpty ? _recipientPhoneController.text.trim() : null,
        merchantName: _recipientNameController.text.trim().isNotEmpty ? _recipientNameController.text.trim() : null,
      );

      if (!mounted) return;
      Navigator.pop(context);

      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              '${widget.product.title} of ${_currencyFormat.format(_selectedAmount)} approved! ${widget.product.fulfilmentNote}',
            ),
            backgroundColor: MoMoColors.success,
            duration: const Duration(seconds: 4),
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Advance request could not be processed. Please check eligibility requirements.'),
            backgroundColor: MoMoColors.error,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e'), backgroundColor: MoMoColors.error),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final appState = AppScope.of(context);
    final userTier = appState.currentTier;
    final isEligible = _isEligible(userTier.type);

    final calculation = LoanCalculation.compute(
      principal: _selectedAmount,
      days: _selectedDays,
      interestRateMonthly: userTier.minInterestRate,
    );

    return Container(
      decoration: const BoxDecoration(
        color: MoMoColors.navyBackground,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: EdgeInsets.only(
        top: 20,
        left: 20,
        right: 20,
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            // Handle bar
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: MoMoColors.borderSubtle,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Header with Icon & Category
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: widget.product.themeColor.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: widget.product.themeColor.withOpacity(0.4)),
                  ),
                  child: Icon(widget.product.icon, color: widget.product.themeColor, size: 28),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            widget.product.title,
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w900,
                              color: MoMoColors.textPrimary,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                            decoration: BoxDecoration(
                              color: widget.product.themeColor.withOpacity(0.15),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              widget.product.categoryTag,
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w800,
                                color: widget.product.themeColor,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        widget.product.description,
                        style: const TextStyle(fontSize: 12, color: MoMoColors.textSecondary),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Fulfilment & Architecture Notice Card
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: MoMoColors.cardNavy,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: MoMoColors.borderSubtle),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.info_outline_rounded, color: MoMoColors.yellow, size: 18),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Settlement & Fulfilment Flow',
                          style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: MoMoColors.textPrimary),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          widget.product.fulfilmentNote,
                          style: const TextStyle(fontSize: 11, color: MoMoColors.textSecondary, height: 1.3),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            if (!isEligible) ...[
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: MoMoColors.error.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: MoMoColors.error.withOpacity(0.4)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.lock_rounded, color: MoMoColors.error, size: 24),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Requires ${widget.product.categoryTag}',
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w800,
                              color: MoMoColors.error,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Your current tier is ${userTier.name}. Build score history and make on-time MoMo payments to unlock.',
                            style: const TextStyle(fontSize: 11, color: MoMoColors.textSecondary),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
            ],

            // Amount Slider / Selector
            Text(
              'Select Advance Amount: ${_currencyFormat.format(_selectedAmount)}',
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: MoMoColors.textPrimary),
            ),
            const SizedBox(height: 8),
            SliderTheme(
              data: SliderTheme.of(context).copyWith(
                activeTrackColor: widget.product.themeColor,
                inactiveTrackColor: MoMoColors.surfaceLight,
                thumbColor: widget.product.themeColor,
                overlayColor: widget.product.themeColor.withOpacity(0.2),
              ),
              child: Slider(
                value: _selectedAmount,
                min: widget.product.minAmount,
                max: widget.product.maxAmount,
                divisions: 10,
                onChanged: isEligible
                    ? (val) {
                        setState(() {
                          _selectedAmount = (val / 10).round() * 10;
                        });
                      }
                    : null,
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(_currencyFormat.format(widget.product.minAmount), style: const TextStyle(fontSize: 11, color: MoMoColors.textMuted)),
                Text(_currencyFormat.format(widget.product.maxAmount), style: const TextStyle(fontSize: 11, color: MoMoColors.textMuted)),
              ],
            ),
            const SizedBox(height: 16),

            // Additional fields if Transport or Supplier Merchant
            if (widget.product.fulfilmentMode == FulfilmentMode.transportMerchant ||
                widget.product.fulfilmentMode == FulfilmentMode.supplierMerchant) ...[
              Text(
                widget.product.fulfilmentMode == FulfilmentMode.transportMerchant
                    ? 'Transport Merchant (Taxi / Bus Operator)'
                    : 'Certified Supplier / Wholesaler',
                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: MoMoColors.textPrimary),
              ),
              const SizedBox(height: 6),
              TextField(
                controller: _recipientNameController,
                enabled: isEligible,
                style: const TextStyle(color: MoMoColors.textPrimary, fontSize: 13),
                decoration: InputDecoration(
                  labelText: 'Merchant Name',
                  labelStyle: const TextStyle(color: MoMoColors.textSecondary, fontSize: 12),
                  filled: true,
                  fillColor: MoMoColors.cardNavy,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: MoMoColors.borderSubtle)),
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _recipientPhoneController,
                enabled: isEligible,
                keyboardType: TextInputType.phone,
                style: const TextStyle(color: MoMoColors.textPrimary, fontSize: 13),
                decoration: InputDecoration(
                  labelText: 'Merchant MoMo MSISDN',
                  labelStyle: const TextStyle(color: MoMoColors.textSecondary, fontSize: 12),
                  filled: true,
                  fillColor: MoMoColors.cardNavy,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: MoMoColors.borderSubtle)),
                ),
              ),
              const SizedBox(height: 16),
            ],

            // Repayment Summary (Shared MoMo Collections)
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: MoMoColors.cardNavy,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: MoMoColors.borderSubtle),
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Principal Amount', style: TextStyle(fontSize: 12, color: MoMoColors.textSecondary)),
                      Text(_currencyFormat.format(calculation.principal), style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: MoMoColors.textPrimary)),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Repayment Period', style: TextStyle(fontSize: 12, color: MoMoColors.textSecondary)),
                      Text('$_selectedDays Days (Payday sync)', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: MoMoColors.textPrimary)),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Repayment Channel', style: TextStyle(fontSize: 12, color: MoMoColors.textSecondary)),
                      const Text('MTN MoMo Collections Prompt', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: MoMoColors.yellow)),
                    ],
                  ),
                  const Divider(color: MoMoColors.borderSubtle, height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Total Repayable', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: MoMoColors.textPrimary)),
                      Text(_currencyFormat.format(calculation.totalRepayable), style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w900, color: MoMoColors.yellow)),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Submit Button
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                onPressed: (isEligible && !_isLoading) ? () => _handleConfirm(context) : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: widget.product.themeColor,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  disabledBackgroundColor: MoMoColors.surfaceLight,
                ),
                child: _isLoading
                    ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                    : Text(
                        isEligible ? 'Confirm & Apply for Advance' : 'Locked for ${userTier.name} Tier',
                        style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
