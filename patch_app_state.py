import re

with open('frontend/lib/state/app_state.dart', 'r') as f:
    content = f.read()

content = content.replace("import 'package:flutter/foundation.dart';", "import 'package:flutter/foundation.dart';\nimport '../models/api_exception.dart';")

login_pattern = r"  Future<bool> login\(String phone, String pin\) async \{.*?\n  \}"
new_login = """  Future<String?> login(String phone, String pin) async {
    if (phone.isEmpty || pin.isEmpty) return 'Please provide phone and PIN';
    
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
      return null; // success
    } on ApiException catch (e) {
      return e.message;
    } catch (e) {
      print('API Login Error: $e');
      return 'An unexpected error occurred during login.';
    }
  }"""

register_pattern = r"  Future<bool> register\(\{.*?\n  \}\) async \{.*?\n  \}"
new_register = """  Future<String?> register({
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
        return null;
      } on ApiException catch (e) {
        return e.message;
      } catch (e) {
        print('API Register Error: $e');
        return 'An unexpected error occurred during registration.';
      }
    }
    return 'Please check all fields and try again.';
  }"""

content = re.sub(login_pattern, new_login, content, flags=re.DOTALL)
content = re.sub(register_pattern, new_register, content, flags=re.DOTALL)

with open('frontend/lib/state/app_state.dart', 'w') as f:
    f.write(content)
