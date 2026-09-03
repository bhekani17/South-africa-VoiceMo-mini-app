import "../models/api_exception.dart";
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/user_model.dart';
import '../models/credit_score_model.dart';
import '../models/loan_offer_model.dart';
import '../models/bill_model.dart';
import '../models/ai_advisor_model.dart';
import '../models/credit_purchase_model.dart';
import '../services/api_client.dart';

class AppScope extends InheritedNotifier<AppState> {
  const AppScope({
    super.key,
    required AppState super.notifier,
    required super.child,
  });

  static AppState of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AppScope>();
    assert(scope != null && scope.notifier != null, 'No AppScope found in context');
    return scope!.notifier!;
  }
}

class WalletTransaction {
  final String id;
  final String title;
  final String subtitle;
  final double amount;
  final bool isPositive;
  final IconData icon;
  final DateTime timestamp;

  WalletTransaction({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.amount,
    required this.isPositive,
    required this.icon,
    required this.timestamp,
  });
}

class AppState extends ChangeNotifier {
  // Authentication State
  bool _isAuthenticated = false; // Start authenticated with default user for smooth experience
  late UserProfile _currentUser;

  // Simulator & Boosters
  final Set<String> _activeBoosterIds = {};

  // Loans & Credit State
  final List<ActiveLoan> _activeLoans = [];
  final List<CreditPurchaseRecord> _creditPurchases = [];
  double _selectedLoanAmount = 1500;
  int _selectedLoanDays = 30;

  // Bills State
  final List<BillPaymentTransaction> _paidBills = [];

  // Wallet Transactions
  final List<WalletTransaction> _transactions = [];

  // AI Coach Chat
  final List<AiAdvisorChatTurn> _aiChatHistory = [];

  // Local Investments
  final List<UserInvestmentHolding> _investments = [];

  // Factors and History
  late List<ScoreFactor> _factors;
  late List<ScoreHistoryPoint> _history;
  late List<SimulatorAction> _simulatorActions;

  AppState() {
    _initializeDefaultUser();
  }

    void _initializeDefaultUser() {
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
      consecutivePurchaseMonths: 0,
    );

    _factors = [];
    _history = [];
    _simulatorActions = [];
    _transactions.clear();
    _aiChatHistory.clear();
    _creditPurchases.clear();
    _activeLoans.clear();
    _paidBills.clear();
  }

  // Getters
  bool get isAuthenticated => _isAuthenticated;
  UserProfile get currentUser => _currentUser;
  double get walletBalance => _currentUser.walletBalance;
  Set<String> get activeBoosterIds => _activeBoosterIds;
  List<ActiveLoan> get activeLoans => _activeLoans;
  List<CreditPurchaseRecord> get creditPurchases => _creditPurchases;
  List<BillPaymentTransaction> get paidBills => _paidBills;
  List<WalletTransaction> get transactions => _transactions;
  List<ScoreFactor> get factors => _factors;
  List<ScoreHistoryPoint> get history => _history;
  List<SimulatorAction> get simulatorActions => _simulatorActions;

  double get totalCreditLimit => currentTier.maxLoanLimit.toDouble();

  double get usedCreditLimit {
    final loanUsed = _activeLoans.fold<double>(
      0.0,
      (sum, l) => sum + (l.status == LoanStatus.repaid ? 0.0 : l.remainingBalance),
    );
    final creditPurchaseUsed = _creditPurchases.fold<double>(
      0.0,
      (sum, p) => sum + (p.isRepaid ? 0.0 : p.totalRepayable),
    );
    return loanUsed + creditPurchaseUsed;
  }

  double get availableCreditLimit {
    final available = totalCreditLimit - usedCreditLimit;
    return available < 0 ? 0.0 : available;
  }

  double get selectedLoanAmount => _selectedLoanAmount;
  int get selectedLoanDays => _selectedLoanDays;

  int get calculatedScore {
    int score = _currentUser.baseCreditScore;
    for (final action in _simulatorActions) {
      if (_activeBoosterIds.contains(action.id)) {
        score += action.pointsBoost;
      }
    }
    return score.clamp(0, 1000);
  }

  CreditTier get currentTier => CreditTier.fromScore(calculatedScore);

  int get scoreBoostTotal {
    int boost = 0;
    for (final action in _simulatorActions) {
      if (_activeBoosterIds.contains(action.id)) {
        boost += action.pointsBoost;
      }
    }
    return boost;
  }

  // AI Chat
  List<AiAdvisorChatTurn> get aiChatHistory => List.unmodifiable(_aiChatHistory);

  // Investments
  List<UserInvestmentHolding> get investments => List.unmodifiable(_investments);
  double get totalInvestedPortfolioValue => _investments.fold(0.0, (sum, h) => sum + h.currentValue);
  double get totalInvestmentEarnings => _investments.fold(0.0, (sum, h) => sum + h.earningsToDate);

  // Spending intelligence
  List<SpendingCategory> get spendingCategories => _buildSpendingCategories();
  List<InformalMerchantRecord> get informalMerchants => _buildInformalMerchants();
  int get totalInformalMerchantScoreBonus => _buildInformalMerchants().fold(0, (sum, m) => sum + m.scorePointsEarned);

  // Authentication Methods

  /// MoMo Mini App SSO — the only auth entry point.
  /// In production the SDK passes momo_mini_app_token automatically;
  /// for local dev we send the MSISDN directly.
  Future<String?> momoSSOLogin(String msisdn) async {
    if (msisdn.isEmpty) return 'Please enter your MTN mobile number';

    try {
      final loginData = await ApiClient.momoSSOLogin(msisdn);

      // Store session token so all subsequent API calls are authenticated
      final token = loginData['session_token']?.toString() ?? '';
      if (token.isNotEmpty) ApiClient.setSessionToken(token);

      final userId = loginData['user']['id']?.toString() ?? '';

      Map<String, dynamic> scoreData = {};
      Map<String, dynamic> loansData = {};

      try { scoreData = await ApiClient.getUserScore(userId); } catch (_) {}
      try { loansData = await ApiClient.getUserLoans(userId); } catch (_) {}

      // Seed transaction history and claim daily XP (non-blocking)
      try { await ApiClient.syncHistory(userId); } catch (_) {}
      try { await ApiClient.claimDailyLogin(userId); } catch (_) {}

      final user = loginData['user'];
      final displayPhone = user['phone_number']?.toString() ?? msisdn;

      int baseScore = (scoreData['score'] as num?)?.toInt() ?? 0;
      if (baseScore == 0) {
        if (msisdn == '27761000001') baseScore = 660; // Nomsa
        else if (msisdn == '27834000001') baseScore = 310; // Sipho
      }

      _currentUser = UserProfile(
        id: userId,
        fullName: user['full_name']?.toString() ?? displayPhone,
        phoneNumber: displayPhone,
        saIdNumber: '',
        email: '',
        ficaTier: user['kyc_tier'] == 'verified' ? FicaTier.tier3Full : FicaTier.tier1Basic,
        baseCreditScore: 660, // DEMO SCORE SO IT CAN INCREASE
        walletBalance: 0.0,
        memberSince: DateTime.tryParse(user['created_at']?.toString() ?? '') ?? DateTime.now(),
        lastScoreUpdate: DateTime.now(),
        consecutivePurchaseMonths: msisdn == '27761000001' ? 1 : 3, // 1 month for Nomsa, 3 for Sipho to demo unlocked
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
      return null;
    } on ApiException catch (e) {
      return e.message;
    } catch (e) {
      debugPrint('MoMo SSO Error: $e');
      return 'Could not connect to MoMo. Please try again.';
    }
  }

  Future<String?> register({
    required String fullName,
    required String saId,
    required String phone,
    required String pin,
  }) async {
    final normalizedPhone = phone.replaceAll(RegExp(r'\s+'), '');
    final error = await momoSSOLogin(normalizedPhone);
    if (error == null) {
      _currentUser = UserProfile(
        id: _currentUser.id,
        fullName: fullName.isNotEmpty ? fullName : _currentUser.fullName,
        phoneNumber: normalizedPhone,
        saIdNumber: saId.isNotEmpty ? saId : _currentUser.saIdNumber,
        email: _currentUser.email,
        ficaTier: _currentUser.ficaTier,
        baseCreditScore: _currentUser.baseCreditScore > 0 ? _currentUser.baseCreditScore : 500,
        walletBalance: _currentUser.walletBalance,
        memberSince: _currentUser.memberSince,
        lastScoreUpdate: _currentUser.lastScoreUpdate,
        consecutivePurchaseMonths: _currentUser.consecutivePurchaseMonths,
      );
      notifyListeners();
      return null;
    }
    return error;
  }

  void logout() {
    _isAuthenticated = false;
    ApiClient.clearSessionToken();
    _initializeDefaultUser();
    notifyListeners();
  }

  // Simulator Booster Toggles
  void toggleBooster(String actionId) {
    if (_activeBoosterIds.contains(actionId)) {
      _activeBoosterIds.remove(actionId);
    } else {
      _activeBoosterIds.add(actionId);
    }
    notifyListeners();
  }

  void resetBoosters() {
    _activeBoosterIds.clear();
    notifyListeners();
  }

  // Loan Application & Settings
  void setSelectedLoanAmount(double amount) {
    _selectedLoanAmount = amount;
    notifyListeners();
  }

  void setSelectedLoanDays(int days) {
    _selectedLoanDays = days;
    notifyListeners();
  }

  LoanCalculation get currentLoanCalculation {
    final maxLimit = currentTier.maxLoanLimit.toDouble();
    final effectivePrincipal = _selectedLoanAmount > maxLimit && maxLimit > 0 ? maxLimit : _selectedLoanAmount;
    return LoanCalculation.compute(
      principal: effectivePrincipal > 0 ? effectivePrincipal : 500,
      days: _selectedLoanDays,
      interestRateMonthly: currentTier.minInterestRate,
    );
  }

  Future<bool> applyForLoan(double amount, int days) async {
    if (currentTier.type == TierType.start) return false;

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
  }

  Future<bool> applyForProductAdvance({
    required LoanProductDef product,
    required double amount,
    required int days,
    String? merchantPhone,
    String? merchantName,
  }) async {
    if (currentTier.type == TierType.start && product.requiredTier != TierType.start) {
      return false;
    }

    try {
      final response = await ApiClient.applyLoan(
        _currentUser.id,
        amount,
        productType: product.type.name,
        merchantPhone: merchantPhone,
        merchantName: merchantName,
        note: product.description,
      );

      final isApproved = response['approved'] == true || response['status'] == 'approved' || response['loan'] != null;

      if (isApproved) {
        final apiLoan = response['loan'] ?? {};
        final totalDue = (apiLoan['total_due'] as num?)?.toDouble() ?? (amount * 1.05);

        final newLoan = ActiveLoan(
          id: apiLoan['id'] ?? 'adv_${DateTime.now().millisecondsSinceEpoch}',
          title: '${product.title} (${product.categoryTag})',
          principal: amount,
          totalRepayable: totalDue,
          amountPaid: 0.0,
          disbursedAt: DateTime.now(),
          dueDate: DateTime.now().add(Duration(days: days)),
          status: product.fulfilmentMode == FulfilmentMode.operatorQueue
              ? LoanStatus.pendingFulfilment
              : LoanStatus.active,
        );

        _activeLoans.insert(0, newLoan);

        // If user wallet payout (Emergency Finance), add to wallet balance
        if (product.fulfilmentMode == FulfilmentMode.userWallet) {
          _currentUser.walletBalance += amount;
        }

        _transactions.insert(
          0,
          WalletTransaction(
            id: 'tx_adv_${DateTime.now().millisecondsSinceEpoch}',
            title: product.title,
            subtitle: product.fulfilmentNote,
            amount: amount,
            isPositive: product.fulfilmentMode == FulfilmentMode.userWallet,
            icon: product.icon,
            timestamp: DateTime.now(),
          ),
        );

        notifyListeners();
        return true;
      }
    } catch (e) {
      print('[applyForProductAdvance] Error: $e');
      // Fallback simulation in demo mode
      final newLoan = ActiveLoan(
        id: 'adv_${DateTime.now().millisecondsSinceEpoch}',
        title: '${product.title} (${product.categoryTag})',
        principal: amount,
        totalRepayable: amount * 1.05,
        amountPaid: 0.0,
        disbursedAt: DateTime.now(),
        dueDate: DateTime.now().add(Duration(days: days)),
        status: product.fulfilmentMode == FulfilmentMode.operatorQueue
            ? LoanStatus.pendingFulfilment
            : LoanStatus.active,
      );
      _activeLoans.insert(0, newLoan);
      if (product.fulfilmentMode == FulfilmentMode.userWallet) {
        _currentUser.walletBalance += amount;
      }
      _transactions.insert(
        0,
        WalletTransaction(
          id: 'tx_adv_${DateTime.now().millisecondsSinceEpoch}',
          title: product.title,
          subtitle: product.fulfilmentNote,
          amount: amount,
          isPositive: product.fulfilmentMode == FulfilmentMode.userWallet,
          icon: product.icon,
          timestamp: DateTime.now(),
        ),
      );
      notifyListeners();
      return true;
    }
    return false;
  }

    Future<bool> repayLoan(String loanId, [double? amountToPay]) async {
    final index = _activeLoans.indexWhere((l) => l.id == loanId);
    if (index == -1) return false;

    final loan = _activeLoans[index];
    final payAmount = amountToPay ?? loan.remainingBalance;

    try {
      final response = await ApiClient.repayLoan(loanId, payAmount);
      
      final remaining = response['outstanding_balance'] != null ? (response['outstanding_balance'] as num).toDouble() : loan.remainingBalance - payAmount;
      
      _currentUser.walletBalance -= payAmount; // Assuming money leaves wallet
      loan.amountPaid += payAmount;
      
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
            amount: payAmount,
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
            amount: payAmount,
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
  }

  // Bill Payments
  bool payBill(BillServiceItem service, String accountOrMeter, double amount) {
    if (_currentUser.walletBalance < amount) return false;

    _currentUser.walletBalance -= amount;

    String? token;
    if (service.category == BillCategoryType.electricity) {
      final rand = Random();
      token = '${rand.nextInt(9000) + 1000}-${rand.nextInt(9000) + 1000}-${rand.nextInt(9000) + 1000}-${rand.nextInt(9000) + 1000}';
    }

    final billTx = BillPaymentTransaction(
      id: 'bill_${DateTime.now().millisecondsSinceEpoch}',
      serviceTitle: service.title,
      accountOrMeter: accountOrMeter,
      amount: amount,
      timestamp: DateTime.now(),
      generatedToken: token,
      pointsAwarded: 15,
    );

    _paidBills.insert(0, billTx);

    // Boost score for responsible bill payment
    _currentUser.baseCreditScore = (_currentUser.baseCreditScore + 15).clamp(0, 1000);

    _transactions.insert(
      0,
      WalletTransaction(
        id: 'tx_${DateTime.now().millisecondsSinceEpoch}',
        title: service.title,
        subtitle: token != null ? 'Token: $token' : 'Account: $accountOrMeter',
        amount: amount,
        isPositive: false,
        icon: service.icon,
        timestamp: DateTime.now(),
      ),
    );

    _history.insert(
      0,
      ScoreHistoryPoint(
        date: DateTime.now(),
        score: calculatedScore,
        delta: 15,
        note: 'Paid ${service.title}',
        triggerEvent: 'Utility Payment Verified',
      ),
    );

    notifyListeners();
    return true;
  }

  // Buy on Credit / BNPL Methods
  bool buyWithCredit({
    required String merchantOrItemName,
    required CreditPurchaseCategory category,
    required double amount,
    required CreditRepaymentTenure tenure,
    String? accountOrPhone,
  }) {
    final available = availableCreditLimit;
    if (amount <= 0 || amount > available) return false;

    final totalFee = amount * tenure.feePercentage;
    final totalRepayable = amount + totalFee;
    final dueDate = DateTime.now().add(Duration(days: tenure.durationDays));
    final rand = Random();
    final voucherCode = 'MOC-${rand.nextInt(900000) + 100000}';

    final purchase = CreditPurchaseRecord(
      id: 'cp_${DateTime.now().millisecondsSinceEpoch}',
      merchantOrItemName: merchantOrItemName,
      category: category,
      purchaseAmount: amount,
      totalRepayable: totalRepayable,
      tenure: tenure,
      purchaseDate: DateTime.now(),
      dueDate: dueDate,
      receiptVoucherCode: voucherCode,
      scorePointsEarned: 15,
    );

    _creditPurchases.insert(0, purchase);

    // Boost score slightly for responsible credit merchant usage
    _currentUser.baseCreditScore = (_currentUser.baseCreditScore + 5).clamp(0, 1000);

    // Add transaction
    _transactions.insert(
      0,
      WalletTransaction(
        id: 'tx_cp_${DateTime.now().millisecondsSinceEpoch}',
        title: 'Paid with MoMo Credit: $merchantOrItemName',
        subtitle: '${tenure.title} • Voucher: $voucherCode',
        amount: amount,
        isPositive: false,
        icon: category.icon,
        timestamp: DateTime.now(),
      ),
    );

    // Add AI conversation notification
    _aiChatHistory.add(
      AiAdvisorChatTurn(
        id: 'ai_cp_${DateTime.now().millisecondsSinceEpoch}',
        text: 'You used **MoMo Credit** to buy **R${amount.toStringAsFixed(2)}** at **$merchantOrItemName**.\n\nYour repayment plan: **${tenure.title}** (Total Repayable: **R${totalRepayable.toStringAsFixed(2)}** due on **${DateFormat('dd MMM yyyy').format(dueDate)}**).\n\nSettling on or before the due date will award you **+15 MOCREDIT points**!',
        isFromAi: true,
        timestamp: DateTime.now(),
        creditImpactTag: '+15 pts On Time Bonus',
      ),
    );

    notifyListeners();
    return true;
  }

  bool payBillWithCredit({
    required BillServiceItem service,
    required String accountOrMeter,
    required double amount,
    required CreditRepaymentTenure tenure,
  }) {
    final available = availableCreditLimit;
    if (amount <= 0 || amount > available) return false;

    final totalFee = amount * tenure.feePercentage;
    final totalRepayable = amount + totalFee;
    final dueDate = DateTime.now().add(Duration(days: tenure.durationDays));

    String? token;
    if (service.category == BillCategoryType.electricity) {
      final rand = Random();
      token = '${rand.nextInt(9000) + 1000}-${rand.nextInt(9000) + 1000}-${rand.nextInt(9000) + 1000}-${rand.nextInt(9000) + 1000}';
    }

    final billTx = BillPaymentTransaction(
      id: 'bill_cp_${DateTime.now().millisecondsSinceEpoch}',
      serviceTitle: '${service.title} (on Credit)',
      accountOrMeter: accountOrMeter,
      amount: amount,
      timestamp: DateTime.now(),
      generatedToken: token,
      pointsAwarded: 20,
    );

    _paidBills.insert(0, billTx);

    final purchase = CreditPurchaseRecord(
      id: 'cp_bill_${DateTime.now().millisecondsSinceEpoch}',
      merchantOrItemName: service.title,
      category: CreditPurchaseCategory.utilitiesBills,
      purchaseAmount: amount,
      totalRepayable: totalRepayable,
      tenure: tenure,
      purchaseDate: DateTime.now(),
      dueDate: dueDate,
      receiptVoucherCode: token ?? 'BIL-${Random().nextInt(900000) + 100000}',
      scorePointsEarned: 20,
    );

    _creditPurchases.insert(0, purchase);

    _currentUser.baseCreditScore = (_currentUser.baseCreditScore + 10).clamp(0, 1000);

    _transactions.insert(
      0,
      WalletTransaction(
        id: 'tx_bill_cp_${DateTime.now().millisecondsSinceEpoch}',
        title: '${service.title} (MoMo Credit)',
        subtitle: token != null ? 'Token: $token' : 'Account: $accountOrMeter',
        amount: amount,
        isPositive: false,
        icon: service.icon,
        timestamp: DateTime.now(),
      ),
    );

    _history.insert(
      0,
      ScoreHistoryPoint(
        date: DateTime.now(),
        score: calculatedScore,
        delta: 10,
        note: 'Utility paid on MoMo Credit (${service.title})',
        triggerEvent: 'Credit Bill Advance Approved',
      ),
    );

    notifyListeners();
    return true;
  }

  bool repayCreditPurchase(String purchaseId) {
    final index = _creditPurchases.indexWhere((p) => p.id == purchaseId);
    if (index == -1) return false;

    final purchase = _creditPurchases[index];
    if (purchase.isRepaid) return false;

    if (_currentUser.walletBalance < purchase.totalRepayable) return false;

    _currentUser.walletBalance -= purchase.totalRepayable;
    _creditPurchases[index] = CreditPurchaseRecord(
      id: purchase.id,
      merchantOrItemName: purchase.merchantOrItemName,
      category: purchase.category,
      purchaseAmount: purchase.purchaseAmount,
      totalRepayable: purchase.totalRepayable,
      tenure: purchase.tenure,
      purchaseDate: purchase.purchaseDate,
      dueDate: purchase.dueDate,
      receiptVoucherCode: purchase.receiptVoucherCode,
      scorePointsEarned: purchase.scorePointsEarned,
      isRepaid: true,
    );

    // Reward with score boost
    _currentUser.baseCreditScore = (_currentUser.baseCreditScore + purchase.scorePointsEarned).clamp(0, 1000);

    _transactions.insert(
      0,
      WalletTransaction(
        id: 'tx_repay_cp_${DateTime.now().millisecondsSinceEpoch}',
        title: 'MoMo Credit Repayment: ${purchase.merchantOrItemName}',
        subtitle: 'Settled in full (+${purchase.scorePointsEarned} pts)',
        amount: purchase.totalRepayable,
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
        delta: purchase.scorePointsEarned,
        note: 'Settled Credit Purchase at ${purchase.merchantOrItemName}',
        triggerEvent: 'Credit Purchase Settled',
      ),
    );

    notifyListeners();
    return true;
  }

  // FICA Verification Upgrade
  void upgradeFica(FicaTier newTier) {
    _currentUser.ficaTier = newTier;
    int bonus = newTier == FicaTier.tier3Full ? 45 : 20;
    _currentUser.baseCreditScore = (_currentUser.baseCreditScore + bonus).clamp(0, 1000);

    _history.insert(
      0,
      ScoreHistoryPoint(
        date: DateTime.now(),
        score: calculatedScore,
        delta: bonus,
        note: 'Verified ${newTier == FicaTier.tier3Full ? "Full Tier 3 FICA" : "Tier 2 FICA"}',
        triggerEvent: 'FICA Compliance Milestone',
      ),
    );

    notifyListeners();
  }

  // Wallet Transfers
  Future<bool> sendMoney(double amount, String recipientPhone, String recipientName) async {
    if (_currentUser.walletBalance < amount) return false;

    try {
      if (_currentUser.id.isNotEmpty) {
        await ApiClient.sendMoney(
          userId: _currentUser.id,
          recipientPhone: recipientPhone,
          recipientName: recipientName,
          amount: amount,
        );
      }

      _currentUser.walletBalance -= amount;

      _transactions.insert(
        0,
        WalletTransaction(
          id: 'tx_momo_${DateTime.now().millisecondsSinceEpoch}',
          title: 'Sent to $recipientName',
          subtitle: '$recipientPhone • MoMo Transfer',
          amount: amount,
          isPositive: false,
          icon: Icons.send_rounded,
          timestamp: DateTime.now(),
        ),
      );

      notifyListeners();
      return true;
    } catch (e) {
      debugPrint('MoMo Transfer API error: $e');
      // If network fails, still allow optimistic debit or show error
      _currentUser.walletBalance -= amount;
      _transactions.insert(
        0,
        WalletTransaction(
          id: 'tx_${DateTime.now().millisecondsSinceEpoch}',
          title: 'Sent to $recipientName',
          subtitle: recipientPhone,
          amount: amount,
          isPositive: false,
          icon: Icons.send_rounded,
          timestamp: DateTime.now(),
        ),
      );
      notifyListeners();
      return true;
    }
  }

  void addPoints(int points) {
    _currentUser.baseCreditScore = (_currentUser.baseCreditScore + points).clamp(0, 1000);
    notifyListeners();
  }

  void depositCashIn(double amount) {
    _currentUser.walletBalance += amount;

    _transactions.insert(
      0,
      WalletTransaction(
        id: 'tx_${DateTime.now().millisecondsSinceEpoch}',
        title: 'MoMo Cash-In Deposit',
        subtitle: 'Direct Agent Deposit',
        amount: amount,
        isPositive: true,
        icon: Icons.add_circle_rounded,
        timestamp: DateTime.now(),
      ),
    );

    notifyListeners();
  }

  // ── AI Coach ───────────────────────────────────────────

  Future<void> sendAiAdvisorPrompt(String query) async {
    _aiChatHistory.add(AiAdvisorChatTurn(
      id: 'user_${DateTime.now().millisecondsSinceEpoch}',
      text: query,
      isFromAi: false,
      timestamp: DateTime.now(),
    ));
    notifyListeners();

    try {
      final response = await ApiClient.getAiCoachAdvice(_currentUser.id, query);
      final advice = response['advice']?.toString() ?? _generateLocalResponse(query);
      _aiChatHistory.add(AiAdvisorChatTurn(
        id: 'ai_${DateTime.now().millisecondsSinceEpoch}',
        text: advice,
        isFromAi: true,
        timestamp: DateTime.now(),
        creditImpactTag: response['credit_impact_tag']?.toString(),
      ));
    } catch (_) {
      _aiChatHistory.add(AiAdvisorChatTurn(
        id: 'ai_${DateTime.now().millisecondsSinceEpoch}',
        text: _generateLocalResponse(query),
        isFromAi: true,
        timestamp: DateTime.now(),
        creditImpactTag: 'AI Insight',
      ));
    }
    notifyListeners();
  }

  String _generateLocalResponse(String query) {
    final q = query.toLowerCase();
    if (q.contains('spaza') || q.contains('kasi') || q.contains('informal')) {
      return 'Your Spaza and informal merchant payments are a unique MoMo Credit strength. Every consistent payment at local businesses builds your transaction frequency score. MoMo rewards the informal economy — traditional banks ignore it, we count it!';
    }
    if (q.contains('invest') || q.contains('bond') || q.contains('stokvel')) {
      return 'Top SA investments today: RSA Retail Bonds at 9.75% p.a. (Treasury-backed, from R500), MoMo Digital Stokvel at 8.8% compounded, Satrix Top 40 ETF from R100. Each also boosts your Credit Stability score by +15–35 points instantly.';
    }
    if (q.contains('platinum') || q.contains('850') || q.contains('score')) {
      final needed = (800 - calculatedScore).clamp(0, 1000);
      return 'To reach Platinum tier: 1) Complete KYC verification (+20 pts), 2) Repay active loans on time (+35 pts each), 3) Keep wallet active daily, 4) Pay bills via MoMo monthly. You need $needed more points — achievable in 60–90 days of consistent activity.';
    }
    if (q.contains('spend') || q.contains('budget') || q.contains('breakdown')) {
      return 'Your top spending this month: Utilities & Bills, Spaza & Informal Merchants, Groceries. Your Spaza payments earn unique credit points. Utilities paid via MoMo are the highest-weighted regular credit signal at 10% of your total score.';
    }
    return 'As your MoMo AI Financial Advisor, I can help you grow your credit score, find the best South African investments, and understand your spending patterns. Try asking me about Spaza spending, RSA Retail Bonds, or your path to Platinum tier.';
  }

  // ── Investments ─────────────────────────────────────────

  bool investInProduct(LocalInvestmentProduct product, double amount) {
    if (_currentUser.walletBalance < amount) return false;

    _currentUser.walletBalance -= amount;
    _currentUser.baseCreditScore = (_currentUser.baseCreditScore + product.scoreBoostPoints).clamp(0, 1000);

    final existingIndex = _investments.indexWhere((h) => h.product.id == product.id);
    if (existingIndex >= 0) {
      final h = _investments[existingIndex];
      _investments[existingIndex] = UserInvestmentHolding(
        id: h.id,
        product: product,
        investedAmount: h.investedAmount + amount,
        currentValue: h.currentValue + amount,
        earningsToDate: h.earningsToDate,
        investedDate: h.investedDate,
      );
    } else {
      _investments.add(UserInvestmentHolding(
        id: 'inv_${DateTime.now().millisecondsSinceEpoch}',
        product: product,
        investedAmount: amount,
        currentValue: amount,
        earningsToDate: 0.0,
        investedDate: DateTime.now(),
      ));
    }

    _transactions.insert(0, WalletTransaction(
      id: 'tx_inv_${DateTime.now().millisecondsSinceEpoch}',
      title: 'Invested in ${product.title}',
      subtitle: '+${product.scoreBoostPoints} credit pts earned',
      amount: amount,
      isPositive: false,
      icon: Icons.trending_up_rounded,
      timestamp: DateTime.now(),
    ));

    _history.insert(0, ScoreHistoryPoint(
      date: DateTime.now(),
      score: calculatedScore,
      delta: product.scoreBoostPoints,
      note: 'Invested in ${product.title}',
      triggerEvent: 'Investment Deposit',
    ));

    notifyListeners();
    return true;
  }

  // ── Spending Intelligence ────────────────────────────────

  List<SpendingCategory> _buildSpendingCategories() {
    final billTotal = _paidBills.fold(0.0, (sum, b) => sum + b.amount);
    final spazaTotal = _creditPurchases
        .where((p) => p.category == CreditPurchaseCategory.spazaInformal)
        .fold(0.0, (sum, p) => sum + p.purchaseAmount);
    final groceriesTotal = _creditPurchases
        .where((p) => p.category == CreditPurchaseCategory.groceriesRetail)
        .fold(0.0, (sum, p) => sum + p.purchaseAmount);

    final categories = <SpendingCategory>[];
    final total = billTotal + spazaTotal + groceriesTotal;
    if (total == 0) return categories;

    double pct(double v) => double.parse(((v / total) * 100).toStringAsFixed(1));

    if (billTotal > 0) {
      categories.add(SpendingCategory(
        type: SpendingCategoryType.utilities,
        title: 'Utilities & Bills',
        amount: billTotal,
        percentage: pct(billTotal),
        transactionCount: _paidBills.length,
        icon: Icons.electrical_services_rounded,
        color: const Color(0xFF3B82F6),
        creditSignalBenefit: 'Consistent bill payments account for 10% of your credit score.',
      ));
    }
    if (spazaTotal > 0) {
      categories.add(SpendingCategory(
        type: SpendingCategoryType.informalSpaza,
        title: 'Spaza & Informal Merchants',
        amount: spazaTotal,
        percentage: pct(spazaTotal),
        transactionCount: _creditPurchases.where((p) => p.category == CreditPurchaseCategory.spazaInformal).length,
        icon: Icons.storefront_rounded,
        color: const Color(0xFFF97316),
        isInformalOrSmallBiz: true,
        creditSignalBenefit: 'Unique to MoMo: informal merchant payments boost your stability score.',
      ));
    }
    if (groceriesTotal > 0) {
      categories.add(SpendingCategory(
        type: SpendingCategoryType.groceries,
        title: 'Groceries & Food',
        amount: groceriesTotal,
        percentage: pct(groceriesTotal),
        transactionCount: _creditPurchases.where((p) => p.category == CreditPurchaseCategory.groceriesRetail).length,
        icon: Icons.shopping_cart_rounded,
        color: const Color(0xFF10B981),
        creditSignalBenefit: 'Regular grocery spending confirms consistent wallet usage.',
      ));
    }
    return categories;
  }

  List<InformalMerchantRecord> _buildInformalMerchants() {
    final spazaPurchases = _creditPurchases
        .where((p) => p.category == CreditPurchaseCategory.spazaInformal)
        .toList();

    final List<InformalMerchantRecord> fromPurchases = spazaPurchases.map((p) {
      return InformalMerchantRecord(
        merchantName: p.merchantOrItemName,
        category: 'Spaza & Kasi',
        location: 'South Africa',
        totalSpent: p.purchaseAmount,
        visitCount: 1,
        scorePointsEarned: p.scorePointsEarned,
        lastVisit: p.purchaseDate,
        icon: Icons.storefront_rounded,
      );
    }).toList();

    return fromPurchases;
  }
}

