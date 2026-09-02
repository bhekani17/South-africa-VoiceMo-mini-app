import re

with open('frontend/lib/state/app_state.dart', 'r') as f:
    content = f.read()

new_init = """  void _initializeDefaultUser() {
    _currentUser = UserProfile(
      id: '',
      fullName: '',
      phoneNumber: '',
      saIdNumber: '',
      email: '',
      ficaTier: FicaTier.tier2Verified,
      baseCreditScore: 0,
      walletBalance: 0.0,
      memberSince: DateTime.now(),
      lastScoreUpdate: DateTime.now(),
    );

    _factors = [];
    _history = [];
    _simulatorActions = [];
    _transactions.clear();
    _aiChatHistory.clear();
    _creditPurchases.clear();
    _activeLoans.clear();
    _paidBills.clear();
  }"""

pattern = r"void _initializeDefaultUser\(\) \{.*?(?=  // Getters)"
content = re.sub(pattern, new_init + "\n\n", content, flags=re.DOTALL)

with open('frontend/lib/state/app_state.dart', 'w') as f:
    f.write(content)
