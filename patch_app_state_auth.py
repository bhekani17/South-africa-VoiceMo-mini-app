import re

with open('frontend/lib/state/app_state.dart', 'r') as f:
    content = f.read()

new_login = """  Future<bool> login(String phone, String pin) async {
    if (phone.isEmpty || pin.isEmpty) return false;
    
    try {
      final loginData = await ApiClient.login(phone, pin);
      final userId = loginData['user']['id'];
      
      final summary = await ApiClient.getUserSummary(userId);
      final scoreData = await ApiClient.getUserScore(userId);
      final loansData = await ApiClient.getUserLoans(userId);
      
      final user = summary['user'] ?? loginData['user'];
      final displayPhone = user['phone_number'] ?? phone;
      _currentUser = UserProfile(
        id: user['id']?.toString() ?? '',
        fullName: user['full_name'] ?? displayPhone,
        phoneNumber: displayPhone,
        saIdNumber: user['sa_id'] ?? '',
        email: '',
        ficaTier: user['kyc_tier'] == 'verified' ? FicaTier.tier3Full : FicaTier.tier1Basic,
        baseCreditScore: (scoreData['score'] as num?)?.toInt() ?? 500,
        walletBalance: 2450.0,
        memberSince: DateTime.tryParse(user['created_at']?.toString() ?? '') ?? DateTime.now(),
        lastScoreUpdate: DateTime.now(),
      );

      _activeLoans.clear();
      final List<dynamic> rawLoans = loansData['loans'] ?? [];
      for (final loan in rawLoans) {
        final disbursedRaw = loan['disbursed_at']?.toString() ?? loan['created_at']?.toString();
        _activeLoans.add(ActiveLoan(
          id: loan['id'].toString(),
          title: 'MoMo Advance',
          principal: (loan['principal'] as num?)?.toDouble() ?? 0,
          totalRepayable: (loan['total_due'] as num?)?.toDouble() ?? 0,
          amountPaid: (loan['amount_paid'] as num?)?.toDouble() ?? 0,
          disbursedAt: DateTime.tryParse(disbursedRaw ?? '') ?? DateTime.now(),
          dueDate: DateTime.tryParse(loan['due_date']?.toString() ?? '') ?? DateTime.now().add(const Duration(days: 30)),
        ));
      }

      _isAuthenticated = true;
      notifyListeners();
      return true;
    } catch (e) {
      print('API Login Error: $e');
      return false;
    }
  }

  Future<bool> register({
    required String fullName,
    required String saId,
    required String phone,
    required String pin,
  }) async {
    if (fullName.isNotEmpty && saId.length == 13 && phone.isNotEmpty && pin.length >= 4) {
      final normalizedPhone = phone.startsWith('+27') ? phone : '+27${phone.replaceFirst(RegExp(r'^0'), '')}';
      try {
        final registerData = await ApiClient.register(fullName, saId, normalizedPhone, pin);
        final user = registerData['user'];
        _currentUser = UserProfile(
          id: user['id']?.toString() ?? '',
          fullName: user['full_name'] ?? fullName,
          phoneNumber: user['phone_number'] ?? normalizedPhone,
          saIdNumber: user['sa_id'] ?? saId,
          email: '',
          ficaTier: FicaTier.tier1Basic,
          baseCreditScore: 500,
          walletBalance: 2450.0,
          memberSince: DateTime.tryParse(user['created_at']?.toString() ?? '') ?? DateTime.now(),
          lastScoreUpdate: DateTime.now(),
        );
        _isAuthenticated = true;
        notifyListeners();
        return true;
      } catch (e) {
        print('API Register Error: $e');
        return false;
      }
    }
    return false;
  }"""

pattern_login_register = r"  Future<bool> login\(String phone, String pin\) async \{.*?\n  \}\n\n  bool register\({\n    required String fullName,\n    required String saId,\n    required String phone,\n    required String pin,\n  }\) \{.*?\n  \}"
content = re.sub(pattern_login_register, new_login, content, flags=re.DOTALL)

with open('frontend/lib/state/app_state.dart', 'w') as f:
    f.write(content)
