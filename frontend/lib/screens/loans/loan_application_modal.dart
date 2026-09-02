import 'package:flutter/material.dart';
import '../../theme/momo_theme.dart';
import '../../models/credit_score_model.dart';
import '../../models/loan_offer_model.dart';
import '../../state/app_state.dart';

class LoanApplicationModal extends StatefulWidget {
  final LoanCalculation calculation;
  final CreditTier tier;

  const LoanApplicationModal({
    super.key,
    required this.calculation,
    required this.tier,
  });

  @override
  State<LoanApplicationModal> createState() => _LoanApplicationModalState();
}

class _LoanApplicationModalState extends State<LoanApplicationModal> {
  bool _agreedToTerms = false;
  bool _isProcessing = false;

  void _handleConfirm() async {
    if (!_agreedToTerms) return;

    setState(() => _isProcessing = true);
    await Future.delayed(const Duration(milliseconds: 1000));

    if (!mounted) return;

    final appState = AppScope.of(context);
    final success = await appState.applyForLoan(
      widget.calculation.principal,
      widget.calculation.days,
    );

    if (!mounted) return;

    setState(() => _isProcessing = false);

    if (success) {
      Navigator.of(context).pop();
      _showSuccessDialog(context);
    }
  }

  void _showSuccessDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: MoMoColors.cardNavy,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: MoMoColors.success.withOpacity(0.15),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.check_circle_rounded, color: MoMoColors.success, size: 48),
            ),
            const SizedBox(height: 16),
            const Text(
              'Disbursement Successful!',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w900,
                color: MoMoColors.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'R ${widget.calculation.principal.toStringAsFixed(2)} has been credited instantly to your MoMo Wallet.',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 13, color: MoMoColors.textSecondary),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: MoMoColors.surfaceLight,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Due Date:', style: TextStyle(color: MoMoColors.textSecondary, fontSize: 12)),
                  Text(
                    '${widget.calculation.dueDate.day}/${widget.calculation.dueDate.month}/${widget.calculation.dueDate.year}',
                    style: const TextStyle(color: MoMoColors.yellow, fontWeight: FontWeight.w800, fontSize: 12),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              height: 46,
              child: ElevatedButton(
                onPressed: () => Navigator.of(ctx).pop(),
                style: ElevatedButton.styleFrom(
                  backgroundColor: MoMoColors.yellow,
                  foregroundColor: MoMoColors.textDark,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: const Text('View in Wallet', style: TextStyle(fontWeight: FontWeight.w800)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final calc = widget.calculation;
    final tier = widget.tier;

    return Container(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 20,
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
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
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: tier.primaryColor.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      '${tier.name.toUpperCase()} OFFER',
                      style: TextStyle(color: tier.primaryColor, fontWeight: FontWeight.w900, fontSize: 11),
                    ),
                  ),
                  const SizedBox(width: 8),
                  const Text(
                    'Loan Agreement',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: MoMoColors.textPrimary),
                  ),
                ],
              ),
              IconButton(
                icon: const Icon(Icons.close_rounded, color: MoMoColors.textSecondary),
                onPressed: () => Navigator.of(context).pop(),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // Loan summary table
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: MoMoColors.surfaceLight,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: MoMoColors.borderSubtle),
            ),
            child: Column(
              children: [
                _buildRow('Borrowed Amount', 'R ${calc.principal.toStringAsFixed(2)}', isBold: true),
                const SizedBox(height: 8),
                _buildRow('Repayment Period', '${calc.days} Days'),
                const SizedBox(height: 8),
                _buildRow('Initiation Fee (MoMo 2%)', 'R ${calc.serviceFee.toStringAsFixed(2)}'),
                const SizedBox(height: 8),
                _buildRow('Interest Rate (${calc.interestRateMonthly}% /mo)', 'R ${calc.interestAmount.toStringAsFixed(2)}'),
                const Divider(color: MoMoColors.borderSubtle, height: 16),
                _buildRow('Total Repayable', 'R ${calc.totalRepayable.toStringAsFixed(2)}', highlight: true),
                const SizedBox(height: 6),
                _buildRow('Weekly Repayment', 'R ${calc.weeklyInstallment.toStringAsFixed(2)} / wk'),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // Terms agreement
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: 24,
                height: 24,
                child: Checkbox(
                  value: _agreedToTerms,
                  activeColor: MoMoColors.yellow,
                  checkColor: MoMoColors.textDark,
                  onChanged: (val) => setState(() => _agreedToTerms = val ?? false),
                ),
              ),
              const SizedBox(width: 8),
              const Expanded(
                child: Text(
                  'I authorize automatic debit from my MoMo Wallet on the due date and agree to the NCR National Credit Act terms.',
                  style: TextStyle(fontSize: 11, color: MoMoColors.textSecondary, height: 1.3),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),

          // Disburse Button
          SizedBox(
            width: double.infinity,
            height: 50,
            child: ElevatedButton(
              onPressed: _agreedToTerms && !_isProcessing ? _handleConfirm : null,
              style: ElevatedButton.styleFrom(
                backgroundColor: MoMoColors.yellow,
                foregroundColor: MoMoColors.textDark,
                disabledBackgroundColor: MoMoColors.surfaceLight,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              ),
              child: _isProcessing
                  ? const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(color: MoMoColors.textDark, strokeWidth: 2.5),
                    )
                  : const Text(
                      'Confirm & Disburse R Now',
                      style: TextStyle(fontWeight: FontWeight.w900, fontSize: 14),
                    ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRow(String label, String value, {bool isBold = false, bool highlight = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: TextStyle(color: highlight ? MoMoColors.yellow : MoMoColors.textSecondary, fontSize: 12)),
        Text(
          value,
          style: TextStyle(
            color: highlight ? MoMoColors.yellow : MoMoColors.textPrimary,
            fontWeight: isBold || highlight ? FontWeight.w800 : FontWeight.w600,
            fontSize: highlight ? 14 : 12,
          ),
        ),
      ],
    );
  }
}
