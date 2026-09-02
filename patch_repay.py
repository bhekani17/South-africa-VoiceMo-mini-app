import re

with open('frontend/lib/state/app_state.dart', 'r') as f:
    content = f.read()

new_method = """  Future<bool> repayLoan(String loanId, double amountToPay) async {
    final index = _activeLoans.indexWhere((l) => l.id == loanId);
    if (index == -1) return false;

    final loan = _activeLoans[index];

    try {
      final response = await ApiClient.repayLoan(loanId, amountToPay);
      
      final remaining = response['outstanding_balance'] != null ? (response['outstanding_balance'] as num).toDouble() : loan.remainingBalance - amountToPay;
      
      _currentUser.walletBalance -= amountToPay; // Assuming money leaves wallet
      loan.amountPaid += amountToPay;
      
      if (response['status'] == 'paid' || remaining <= 0) {
        loan.status = LoanStatus.repaid;
        
        // Reward prompt repayment with credit score bonus!
        _currentUser.baseCreditScore = (_currentUser.baseCreditScore + 35).clamp(0, 1000);

        _transactions.insert(
          0,
          WalletTransaction(
            id: 'tx_repay_${DateTime.now().millisecondsSinceEpoch}',
            title: 'Loan Settlement: ${loan.title}',
            subtitle: 'Repayment Completed (+35 Score Boost)',
            amount: amountToPay,
            isPositive: false,
            icon: Icons.check_circle_rounded,
            timestamp: DateTime.now(),
          ),
        );

        _history.insert(
          0,
          ScoreHistoryPoint(
            date: DateTime.now(),
            score: calculatedScore,
            delta: 35,
            note: 'Settled ${loan.title} in full',
            triggerEvent: 'Loan Repayment Completed',
          ),
        );
      } else {
        _transactions.insert(
          0,
          WalletTransaction(
            id: 'tx_repay_partial_${DateTime.now().millisecondsSinceEpoch}',
            title: 'Partial Repayment: ${loan.title}',
            subtitle: 'Outstanding: R$remaining',
            amount: amountToPay,
            isPositive: false,
            icon: Icons.sync_rounded,
            timestamp: DateTime.now(),
          ),
        );
      }
      
      notifyListeners();
      return true;
    } catch(e) {
      print('Repayment Error: $e');
    }
    return false;
  }"""

pattern = r"bool repayLoan\(String loanId\) \{.*?(?=  // Bill Payments)"
content = re.sub(pattern, new_method + "\n\n", content, flags=re.DOTALL)

with open('frontend/lib/state/app_state.dart', 'w') as f:
    f.write(content)
