import re

with open('frontend/lib/state/app_state.dart', 'r') as f:
    content = f.read()

new_method = """  Future<bool> applyForLoan(double amount, int days) async {
    if (currentTier.type == TierType.bronze) return false;

    try {
      // 1. Call our Cloudflare API
      final response = await ApiClient.applyLoan(_currentUser.id, amount);
      
      // 2. Parse the API decision
      if (response['approved'] == true) {
        final apiLoan = response['loan'];
        
        final newLoan = ActiveLoan(
          id: apiLoan['id'] ?? 'loan_${DateTime.now().millisecondsSinceEpoch}',
          title: '${currentTier.name} Consumer Advance',
          principal: (apiLoan['principal'] as num?)?.toDouble() ?? amount,
          totalRepayable: (apiLoan['total_due'] as num?)?.toDouble() ?? amount,
          amountPaid: 0.0,
          disbursedAt: DateTime.now(),
          dueDate: DateTime.now().add(Duration(days: days)),
        );

        _activeLoans.add(newLoan);
        _currentUser.walletBalance += amount; // Disbursed to wallet!

        _transactions.insert(
          0,
          WalletTransaction(
            id: 'tx_loan_${DateTime.now().millisecondsSinceEpoch}',
            title: '${currentTier.name} API Loan Disbursal',
            subtitle: 'Real MoMo Credit via Cloudflare',
            amount: amount,
            isPositive: true,
            icon: Icons.account_balance_wallet_rounded,
            timestamp: DateTime.now(),
          ),
        );

        notifyListeners();
        return true;
      }
    } catch (e) {
      print('Loan Application Error: $e');
    }
    return false;
  }"""

pattern = r"bool applyForLoan\(double amount, int days\) \{.*?(?=  bool repayLoan\(String loanId\) \{)"
content = re.sub(pattern, new_method + "\n\n", content, flags=re.DOTALL)

with open('frontend/lib/state/app_state.dart', 'w') as f:
    f.write(content)
