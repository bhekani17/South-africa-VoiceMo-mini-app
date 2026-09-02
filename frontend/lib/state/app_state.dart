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

  // Authentication Methods
    Future<bool> login(String phone, String pin) async {
    if (phone.isEmpty) return false;
    
    try {
      final loginData = await ApiClient.login(phone);
      final userId = loginData['user_id'];
      
      final summary = await ApiClient.getUserSummary(userId);
      final scoreData = await ApiClient.getUserScore(userId);
      final loansData = await ApiClient.getUserLoans(userId);
      
      final user = summary['user'];
      _currentUser = UserProfile(
        id: user['id'],
        fullName: 'MoMo API User',
        phoneNumber: user['momo_user_id'],
        saIdNumber: '9204155829088',
        email: 'user@momo.za',
        ficaTier: FicaTier.tier2Verified,
        baseCreditScore: scoreData['score'] ?? 500,
        walletBalance: 2450.00, // Mock balance as MoMo doesn't provide real balance via these endpoints
        memberSince: DateTime.parse(user['created_at']),
        lastScoreUpdate: DateTime.now(),
      );

      _activeLoans.clear();
      final List<dynamic> rawLoans = loansData['loans'] ?? [];
      for (var loan in rawLoans) {
        _activeLoans.add(ActiveLoan(
          id: loan['id'].toString(),
          title: 'MoMo Advance',
          principal: (loan['principal'] as num).toDouble(),
          totalRepayable: (loan['total_due'] as num).toDouble(),
          amountPaid: (loan['amount_paid'] as num).toDouble(),
          disbursedAt: DateTime.parse(loan['disbursed_at']),
          dueDate: DateTime.parse(loan['due_date']),
        ));
      }

      _isAuthenticated = true;
      notifyListeners();
      return true;
    } catch(e) {
      print('API Login Error: $e');
      // Fallback for UI testing if API fails
      _isAuthenticated = true;
      notifyListeners();
      return true; 
    }
  }

  bool register({
    required String fullName,
    required String saId,
    required String phone,
    required String pin,
  }) {
    if (fullName.isNotEmpty && saId.length == 13 && phone.isNotEmpty && pin.length >= 4) {
      _currentUser = UserProfile(
        id: 'usr_${DateTime.now().millisecondsSinceEpoch}',
        fullName: fullName,
        phoneNumber: phone.startsWith('+27') ? phone : '+27 ${phone.replaceAll('^0', '')}',
        saIdNumber: saId,
        email: '${fullName.toLowerCase().replaceAll(' ', '.')}@momo.za',
        ficaTier: FicaTier.tier2Verified,
        baseCreditScore: 520, // Starting score for new verified registration
        walletBalance: 500.00, // Welcome gift
        memberSince: DateTime.now(),
        lastScoreUpdate: DateTime.now(),
      );
      _isAuthenticated = true;
      notifyListeners();
      return true;
    }
    return false;
  }

  void logout() {
    _isAuthenticated = false;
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
  }

    Future<bool> repayLoan(String loanId, double amountToPay) async {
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
  bool sendMoney(double amount, String recipientPhone, String recipientName) {
    if (_currentUser.walletBalance < amount) return false;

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

  // Default Mock Datasets
            }

