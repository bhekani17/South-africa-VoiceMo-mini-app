import 'dart:math';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/user_model.dart';
import '../models/credit_score_model.dart';
import '../models/loan_offer_model.dart';
import '../models/bill_model.dart';
import '../models/ai_advisor_model.dart';
import '../models/credit_purchase_model.dart';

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
  bool _isAuthenticated = true; // Start authenticated with default user for smooth experience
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
      id: 'usr_momo_001',
      fullName: 'Sipho Dlamini',
      phoneNumber: '+27 82 771 9054',
      saIdNumber: '9204155829088',
      email: 'sipho.dlamini@momo.za',
      ficaTier: FicaTier.tier2Verified,
      baseCreditScore: 680,
      walletBalance: 2450.00,
      memberSince: DateTime.now().subtract(const Duration(days: 420)),
      lastScoreUpdate: DateTime.now().subtract(const Duration(days: 2)),
    );

    _factors = _generateDefaultFactors();
    _history = _generateDefaultHistory();
    _simulatorActions = _generateDefaultSimulatorActions();
    _generateDefaultTransactions();
    _initAiAdvisorDefaults();
    _initCreditPurchaseDefaults();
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
  bool login(String phone, String pin) {
    if (phone.isNotEmpty && pin.length >= 4) {
      _isAuthenticated = true;
      notifyListeners();
      return true;
    }
    return false;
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

  bool applyForLoan(double amount, int days) {
    if (currentTier.type == TierType.bronze) return false;

    final calc = LoanCalculation.compute(
      principal: amount,
      days: days,
      interestRateMonthly: currentTier.minInterestRate,
    );

    final newLoan = ActiveLoan(
      id: 'loan_${DateTime.now().millisecondsSinceEpoch}',
      title: '${currentTier.name} Consumer Advance',
      principal: amount,
      totalRepayable: calc.totalRepayable,
      amountPaid: 0.0,
      disbursedAt: DateTime.now(),
      dueDate: calc.dueDate,
    );

    _activeLoans.add(newLoan);
    _currentUser.walletBalance += amount;

    _transactions.insert(
      0,
      WalletTransaction(
        id: 'tx_${DateTime.now().millisecondsSinceEpoch}',
        title: '${currentTier.name} Loan Disbursal',
        subtitle: 'Instant MoMo Credit to Wallet',
        amount: amount,
        isPositive: true,
        icon: Icons.account_balance_wallet_rounded,
        timestamp: DateTime.now(),
      ),
    );

    notifyListeners();
    return true;
  }

  bool repayLoan(String loanId) {
    final index = _activeLoans.indexWhere((l) => l.id == loanId);
    if (index == -1) return false;

    final loan = _activeLoans[index];
    final remaining = loan.remainingBalance;

    if (_currentUser.walletBalance < remaining) return false;

    _currentUser.walletBalance -= remaining;
    loan.amountPaid = loan.totalRepayable;
    loan.status = LoanStatus.repaid;

    // Reward prompt repayment with credit score bonus!
    _currentUser.baseCreditScore = (_currentUser.baseCreditScore + 35).clamp(0, 1000);

    _transactions.insert(
      0,
      WalletTransaction(
        id: 'tx_${DateTime.now().millisecondsSinceEpoch}',
        title: 'Loan Settlement: ${loan.title}',
        subtitle: 'Repayment Completed (+35 Score Boost)',
        amount: remaining,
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

    notifyListeners();
    return true;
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
  List<ScoreFactor> _generateDefaultFactors() {
    return [
      const ScoreFactor(
        category: FactorCategory.repaymentHistory,
        title: 'Repayment History',
        weightPercentage: 35.0,
        ratingScore: 0.85,
        statusLabel: 'Great Record',
        impact: FactorImpact.positive,
        summary: '2 out of 2 consumer advances repaid early with zero late days',
        whyItMatters: 'Past repayment behavior is 35% of your score. Flawless settlements build trust rapidly.',
        details: [
          'Personal advances completed: 2 / 2',
          'Average settlement: 2 days before due date',
          'Current active defaults: 0',
        ],
        actionableTip: 'Continue settling advances on or before the due date.',
        icon: Icons.history_rounded,
      ),
      const ScoreFactor(
        category: FactorCategory.incomeRegularity,
        title: 'Income Inflows',
        weightPercentage: 20.0,
        ratingScore: 0.78,
        statusLabel: 'Regular Monthly Wages',
        impact: FactorImpact.positive,
        summary: 'Monthly direct wage deposits around the 25th of each month',
        whyItMatters: 'Predictable wage deposits prove recurring capacity to handle personal credit.',
        details: [
          'Monthly inflow avg: R12,400',
          'Inflow consistency: 94%',
          'Source: Direct payroll deposit',
        ],
        actionableTip: 'Keep your primary wage deposit active on MoMo.',
        icon: Icons.payments_rounded,
      ),
      const ScoreFactor(
        category: FactorCategory.balanceStability,
        title: 'Balance Stability',
        weightPercentage: 15.0,
        ratingScore: 0.68,
        statusLabel: 'Healthy Cushion',
        impact: FactorImpact.positive,
        summary: 'Maintains average daily wallet buffer above R1,500',
        whyItMatters: 'Maintaining funds in your wallet prevents payment defaults.',
        details: [
          'Monthly spend ratio: 54%',
          'Average monthly balance: R1,850.00',
          'Zero-balance days: 0 in last 90 days',
        ],
        actionableTip: 'Keep a R2,000 savings buffer to reach 800+ Gold score.',
        icon: Icons.account_balance_wallet_rounded,
      ),
      const ScoreFactor(
        category: FactorCategory.transactionConsistency,
        title: 'Transaction Consistency',
        weightPercentage: 15.0,
        ratingScore: 0.75,
        statusLabel: 'Frequent Spender',
        impact: FactorImpact.positive,
        summary: 'Active everyday grocery payments, transport, and airtime',
        whyItMatters: 'Everyday active wallet usage builds a rich behavioral track record.',
        details: [
          'Monthly transactions: 32',
          'Supermarket checkouts: 10 (Shoprite, Pick n Pay)',
          'Airtime & Data: Regular monthly bundles',
        ],
        actionableTip: 'Use MoMo Scan to Pay for weekly groceries.',
        icon: Icons.sync_alt_rounded,
      ),
      const ScoreFactor(
        category: FactorCategory.accountAgeKyc,
        title: 'Account Age & KYC',
        weightPercentage: 10.0,
        ratingScore: 0.80,
        statusLabel: 'Tier 2 Verified',
        impact: FactorImpact.positive,
        summary: 'SA Smart ID & biometrics verified with 1.8 years on MoMo',
        whyItMatters: 'FICA compliance and account longevity confirm authentic customer identity.',
        details: [
          'Account tenure: 1 year 8 months',
          'KYC Status: Level 2 Verified',
        ],
        actionableTip: 'Upload Proof of Residential Address to reach Full Tier 3 (+30 pts).',
        icon: Icons.verified_user_rounded,
      ),
      const ScoreFactor(
        category: FactorCategory.billPayments,
        title: 'Bill Payments',
        weightPercentage: 5.0,
        ratingScore: 0.70,
        statusLabel: 'Active Electricity & TV',
        impact: FactorImpact.positive,
        summary: 'Eskom prepaid electricity and DSTV paid monthly via MoMo',
        whyItMatters: 'Paying recurring household bills on time demonstrates financial discipline.',
        details: [
          'Eskom prepaid: 1x monthly',
          'DSTV Family: Active auto-pay',
        ],
        actionableTip: 'Link municipal water bills to max out this category.',
        icon: Icons.receipt_long_rounded,
      ),
    ];
  }

  List<ScoreHistoryPoint> _generateDefaultHistory() {
    return [
      ScoreHistoryPoint(
        date: DateTime.now().subtract(const Duration(days: 120)),
        score: 540,
        delta: 25,
        note: 'Upgraded to Silver Tier',
        triggerEvent: 'FICA Tier 2 Verified',
      ),
      ScoreHistoryPoint(
        date: DateTime.now().subtract(const Duration(days: 60)),
        score: 610,
        delta: 70,
        note: 'Repaid R1,200 Consumer Advance early',
        triggerEvent: 'Flawless Settlement',
      ),
      ScoreHistoryPoint(
        date: DateTime.now().subtract(const Duration(days: 14)),
        score: 680,
        delta: 70,
        note: 'Unlocked Gold Tier (up to R5,000)',
        triggerEvent: 'Regular Payroll Linkage',
      ),
    ];
  }

  List<SimulatorAction> _generateDefaultSimulatorActions() {
    return [
      const SimulatorAction(
        id: 'boost_fica3',
        title: 'Upload Proof of Residential Address (FICA Tier 3)',
        subtitle: 'Reach maximum identity verification level',
        pointsBoost: 35,
        category: FactorCategory.accountAgeKyc,
        icon: Icons.home_work_rounded,
      ),
      const SimulatorAction(
        id: 'boost_eskom',
        title: 'Pay 2 Eskom Prepaid Electricity Tokens on MoMo',
        subtitle: 'Solidify your monthly utility track record',
        pointsBoost: 25,
        category: FactorCategory.billPayments,
        icon: Icons.bolt_rounded,
      ),
      const SimulatorAction(
        id: 'boost_buffer',
        title: 'Maintain R2,500 wallet buffer for 30 days',
        subtitle: 'Prove strong personal liquidity cushion',
        pointsBoost: 40,
        category: FactorCategory.balanceStability,
        icon: Icons.savings_rounded,
      ),
      const SimulatorAction(
        id: 'boost_supermarket',
        title: 'Pay at 4 Supermarket Checkouts with MoMo QR',
        subtitle: 'Use wallet for weekly grocery shopping',
        pointsBoost: 20,
        category: FactorCategory.transactionConsistency,
        icon: Icons.shopping_basket_rounded,
      ),
    ];
  }

  void _generateDefaultTransactions() {
    _transactions.addAll([
      WalletTransaction(
        id: 'tx_00',
        title: "Sipho's Corner Spaza Shop",
        subtitle: 'MoMo QR • Bread & Milk Essentials',
        amount: 85.00,
        isPositive: false,
        icon: Icons.storefront_rounded,
        timestamp: DateTime.now().subtract(const Duration(hours: 2)),
      ),
      WalletTransaction(
        id: 'tx_01',
        title: 'Shoprite Supermarket',
        subtitle: 'Scan to Pay Grocery Checkout',
        amount: 342.50,
        isPositive: false,
        icon: Icons.shopping_cart_rounded,
        timestamp: DateTime.now().subtract(const Duration(hours: 6)),
      ),
      WalletTransaction(
        id: 'tx_02',
        title: 'Eskom Prepaid Electricity',
        subtitle: 'Token: 4892-1192-3841-5502',
        amount: 250.00,
        isPositive: false,
        icon: Icons.bolt_rounded,
        timestamp: DateTime.now().subtract(const Duration(days: 1)),
      ),
      WalletTransaction(
        id: 'tx_03',
        title: 'Mama Nomsa Fresh Fruit & Veg',
        subtitle: 'Local Township Market Stall • QR Pay',
        amount: 65.00,
        isPositive: false,
        icon: Icons.eco_rounded,
        timestamp: DateTime.now().subtract(const Duration(days: 2)),
      ),
      WalletTransaction(
        id: 'tx_04',
        title: 'Monthly Salary Deposit',
        subtitle: 'Direct Employer Deposit',
        amount: 12400.00,
        isPositive: true,
        icon: Icons.payments_rounded,
        timestamp: DateTime.now().subtract(const Duration(days: 7)),
      ),
    ]);
  }

  // ==========================================
  // AI FINANCIAL ADVISOR & INVESTMENTS ENGINE
  // ==========================================
  final List<UserInvestmentHolding> _investments = [];
  final List<AiAdvisorChatTurn> _aiChatHistory = [];
  final List<InformalMerchantRecord> _informalMerchants = [];

  List<UserInvestmentHolding> get investments => _investments;
  List<AiAdvisorChatTurn> get aiChatHistory => _aiChatHistory;
  List<InformalMerchantRecord> get informalMerchants => _informalMerchants;

  double get totalInvestedPortfolioValue {
    return _investments.fold(0.0, (sum, item) => sum + item.currentValue);
  }

  double get totalInvestmentEarnings {
    return _investments.fold(0.0, (sum, item) => sum + item.earningsToDate);
  }

  int get totalInformalMerchantScoreBonus {
    return _informalMerchants.fold(0, (sum, item) => sum + item.scorePointsEarned);
  }

  List<SpendingCategory> get spendingCategories {
    return const [
      SpendingCategory(
        type: SpendingCategoryType.informalSpaza,
        title: 'Spaza & Informal Merchants',
        amount: 920.00,
        percentage: 24.5,
        transactionCount: 14,
        icon: Icons.storefront_rounded,
        color: Color(0xFFF97316),
        isInformalOrSmallBiz: true,
        creditSignalBenefit: 'Positive MoMo QR merchant consistency (+30 pts to score)',
      ),
      SpendingCategory(
        type: SpendingCategoryType.groceries,
        title: 'Supermarket Groceries',
        amount: 1450.00,
        percentage: 38.6,
        transactionCount: 6,
        icon: Icons.shopping_bag_rounded,
        color: Color(0xFF10B981),
        creditSignalBenefit: 'Regular essential spend signals steady living baseline',
      ),
      SpendingCategory(
        type: SpendingCategoryType.utilities,
        title: 'Prepaid Utilities & DSTV',
        amount: 580.00,
        percentage: 15.4,
        transactionCount: 3,
        icon: Icons.bolt_rounded,
        color: Color(0xFFF59E0B),
        creditSignalBenefit: 'Directly influences 5% Bill Reliability factor',
      ),
      SpendingCategory(
        type: SpendingCategoryType.transport,
        title: 'Transport & Commute',
        amount: 480.00,
        percentage: 12.8,
        transactionCount: 8,
        icon: Icons.directions_bus_rounded,
        color: Color(0xFF06B6D4),
        creditSignalBenefit: 'Consistent daily mobility signals active employment',
      ),
      SpendingCategory(
        type: SpendingCategoryType.airtimeData,
        title: 'MTN Airtime & Bundles',
        amount: 325.00,
        percentage: 8.7,
        transactionCount: 5,
        icon: Icons.phone_android_rounded,
        color: Color(0xFF8B5CF6),
        creditSignalBenefit: 'Data recharge frequency rewards telecommunications score signal',
      ),
    ];
  }

  void _initAiAdvisorDefaults() {
    // Initial Investments
    _investments.add(
      UserInvestmentHolding(
        id: 'inv_01',
        product: LocalInvestmentProduct.defaultProducts.first, // RSA Retail Bonds
        investedAmount: 500.00,
        currentValue: 538.50,
        earningsToDate: 38.50,
        investedDate: DateTime.now().subtract(const Duration(days: 90)),
      ),
    );

    // Informal Merchants tracked
    _informalMerchants.addAll([
      InformalMerchantRecord(
        merchantName: "Sipho's Corner Spaza",
        category: 'Spaza & General Grocery',
        location: 'Soweto, Ward 12',
        totalSpent: 480.00,
        visitCount: 8,
        scorePointsEarned: 18,
        lastVisit: DateTime.now().subtract(const Duration(hours: 2)),
        icon: Icons.storefront_rounded,
      ),
      InformalMerchantRecord(
        merchantName: 'Mama Nomsa Fresh Fruit & Veg',
        category: 'Informal Fresh Produce',
        location: 'Kasi Market Square',
        totalSpent: 260.00,
        visitCount: 5,
        scorePointsEarned: 12,
        lastVisit: DateTime.now().subtract(const Duration(days: 2)),
        icon: Icons.eco_rounded,
      ),
      InformalMerchantRecord(
        merchantName: 'Gomora Express Kasi Carwash',
        category: 'Township Micro-Service',
        location: 'Alex Township',
        totalSpent: 180.00,
        visitCount: 2,
        scorePointsEarned: 8,
        lastVisit: DateTime.now().subtract(const Duration(days: 5)),
        icon: Icons.local_car_wash_rounded,
      ),
    ]);

    // Initial AI Chat Turn
    _aiChatHistory.add(
      AiAdvisorChatTurn(
        id: 'ai_msg_01',
        text: 'Sawubona Sipho! I am your **MoMo AI Financial Advisor**.\n\nI analyzed your spending: You spent **R920** across 14 purchases at local Spaza shops and informal merchants this month. Every time you pay small township businesses using MoMo QR, our credit engine captures your transaction consistency and rewards you with **+38 credit stability points**!\n\nTo reach the **Platinum 850+ tier**, I recommend locking R500 into **RSA Retail Savings Bonds (9.75% p.a.)** or starting a **MoMo Digital Stokvel**.',
        isFromAi: true,
        timestamp: DateTime.now().subtract(const Duration(minutes: 5)),
        actionSuggestions: [
          'How does Spaza shopping boost my score?',
          'Recommend best SA investment for R300',
          'Analyze my monthly spending breakdown',
          'How do I reach Platinum 850 credit tier?',
        ],
        recommendedProduct: LocalInvestmentProduct.defaultProducts.first,
        creditImpactTag: '+25 pts Stability Boost',
      ),
    );
  }

  // Invest in Local Product
  bool investInProduct(LocalInvestmentProduct product, double amount) {
    if (amount <= 0 || amount > _currentUser.walletBalance) {
      return false;
    }

    _currentUser.walletBalance -= amount;

    // Check if existing holding
    final existingIndex = _investments.indexWhere((i) => i.product.id == product.id);
    if (existingIndex >= 0) {
      final existing = _investments[existingIndex];
      _investments[existingIndex] = UserInvestmentHolding(
        id: existing.id,
        product: product,
        investedAmount: existing.investedAmount + amount,
        currentValue: existing.currentValue + amount,
        earningsToDate: existing.earningsToDate,
        investedDate: existing.investedDate,
      );
    } else {
      _investments.add(
        UserInvestmentHolding(
          id: 'inv_${DateTime.now().millisecondsSinceEpoch}',
          product: product,
          investedAmount: amount,
          currentValue: amount,
          earningsToDate: 0.0,
          investedDate: DateTime.now(),
        ),
      );
    }

    _currentUser.baseCreditScore = (_currentUser.baseCreditScore + product.scoreBoostPoints).clamp(0, 1000);

    // Record wallet transaction
    _transactions.insert(
      0,
      WalletTransaction(
        id: 'tx_inv_${DateTime.now().millisecondsSinceEpoch}',
        title: 'Investment: ${product.title}',
        subtitle: '${product.tag} • ${product.returnRateDescription}',
        amount: amount,
        isPositive: false,
        icon: product.icon,
        timestamp: DateTime.now(),
      ),
    );

    // Add AI confirmation message
    _aiChatHistory.add(
      AiAdvisorChatTurn(
        id: 'ai_${DateTime.now().millisecondsSinceEpoch}',
        text: 'Congratulations Sipho! You invested **R${amount.toStringAsFixed(2)}** into **${product.title}** (${product.returnRateDescription}).\n\nThis sovereign-grade asset directly enhances your **Wallet Balance Stability rating**, awarding **+${product.scoreBoostPoints} points** to your MOCREDIT Score! Your new score is **$calculatedScore pts**.',
        isFromAi: true,
        timestamp: DateTime.now(),
        creditImpactTag: '+${product.scoreBoostPoints} Score Boost',
      ),
    );

    notifyListeners();
    return true;
  }

  // Send interactive AI prompt
  void sendAiAdvisorPrompt(String userText) {
    if (userText.trim().isEmpty) return;

    // 1. Add User Message
    _aiChatHistory.add(
      AiAdvisorChatTurn(
        id: 'user_${DateTime.now().millisecondsSinceEpoch}',
        text: userText,
        isFromAi: false,
        timestamp: DateTime.now(),
      ),
    );

    // 2. Generate intelligent South African contextual response
    final lower = userText.toLowerCase();
    String responseText = '';
    LocalInvestmentProduct? recommended;
    List<String> nextActions = [];
    String? impactTag;

    if (lower.contains('spaza') || lower.contains('informal') || lower.contains('small business') || lower.contains('kasi')) {
      responseText = '**How Buying at Small & Informal Businesses Builds Credit:**\n\n'
          'Traditional banks ignore informal township economies, but MoMo Credit specifically treats **Spaza shop, street stall, and local merchant QR payments** as high-velocity behavioral trust signals!\n\n'
          '• **Frequency Signal**: 14 visits to local merchants this month shows healthy day-to-day liquidity.\n'
          '• **Township Economic Multiplier**: Paying via MoMo formalizes local merchant receipts, helping them build merchant credit limits too!\n'
          '• **Score Impact**: You have earned **+$totalInformalMerchantScoreBonus pts** from informal merchant activity alone.';
      nextActions = ['Show my Spaza merchant list', 'Best investment for small savings', 'How to reach 800 score?'];
      impactTag = '+$totalInformalMerchantScoreBonus pts Earned';
    } else if (lower.contains('invest') || lower.contains('rsa') || lower.contains('bond') || lower.contains('stokvel') || lower.contains('etf')) {
      recommended = LocalInvestmentProduct.defaultProducts[0]; // RSA Bonds
      responseText = '**Top Local South African Investment Opportunities:**\n\n'
          '1. **RSA Retail Savings Bonds** (9.75% p.a. Fixed): Minimum R500. Zero risk, National Treasury guaranteed.\n'
          '2. **MoMo Digital Stokvel** (8.80% Compounded): Minimum R150. Collective community yield.\n'
          '3. **Satrix Top 40 ETF** (12.4% avg): Fractional shares in SA’s blue-chip giants on the JSE.\n'
          '4. **Township SME Growth Pool** (11.5% Yield): Direct micro-loans to verified township traders.\n\n'
          'Holding at least one local investment increases your loan approval ceiling by up to **R15,000**.';
      nextActions = ['Invest R500 in RSA Bonds', 'Join MoMo Stokvel (R150)', 'Explain Township SME Pool'];
      impactTag = '+25 to +35 pts Score Boost';
    } else if (lower.contains('platinum') || lower.contains('800') || lower.contains('score') || lower.contains('boost')) {
      responseText = '**Your Personalized Blueprint to Platinum Tier (850+ pts):**\n\n'
          '• **Current Score**: $calculatedScore pts (${currentTier.name} Tier)\n'
          '• **Points Needed for Next Level**: ${(currentTier.nextTier?.minScore ?? 1000) - calculatedScore} pts\n\n'
          '**3 Quickest Actions:**\n'
          '1. **Lock R500 in RSA Bonds**: +25 points (Asset backing)\n'
          '2. **Pay Eskom Electricity via MoMo**: +15 points (Utility reliability)\n'
          '3. **Upload Proof of Address (FICA Tier 3)**: +45 points in Profile tab!';
      nextActions = ['Start RSA Bond Investment', 'Pay Eskom Bill Now', 'Upgrade FICA KYC'];
      impactTag = 'Target: 850 Platinum';
    } else if (lower.contains('spend') || lower.contains('breakdown') || lower.contains('budget')) {
      responseText = '**Your Monthly Spending Intelligence:**\n\n'
          '• **Supermarket Groceries**: R1,450 (38.6%)\n'
          '• **Spaza & Local Vendors**: R920 (24.5% - 14 visits)\n'
          '• **Utilities & DSTV**: R580 (15.4%)\n'
          '• **Transport**: R480 (12.8%)\n'
          '• **MTN Airtime/Data**: R325 (8.7%)\n\n'
          '**Advisor Tip**: You have **R2,450.00** remaining wallet balance. Allocating R500 (20%) into high-yield local savings will safeguard your emergency buffer and boost score stability.';
      nextActions = ['Explore Local SA Investments', 'How does Spaza shopping help me?', 'Simulate Score Boost'];
      impactTag = 'Balanced 50/30/20 Budget';
    } else {
      responseText = '**MoMo AI Financial Insight:**\n\n'
          'You are managing your finances well with an active **$calculatedScore MOCREDIT score** in the **${currentTier.name} Tier**!\n\n'
          'Your active purchases at local Spaza shops and on-time utility bills give you strong eligibility for credit up to **${currentTier.maxLoanLimitFormatted}**.\n\n'
          'How else can I assist your financial journey today?';
      nextActions = [
        'Recommend best SA investment',
        'How does Spaza shopping boost score?',
        'Show my spending breakdown',
      ];
    }

    _aiChatHistory.add(
      AiAdvisorChatTurn(
        id: 'ai_${DateTime.now().millisecondsSinceEpoch}',
        text: responseText,
        isFromAi: true,
        timestamp: DateTime.now(),
        actionSuggestions: nextActions,
        recommendedProduct: recommended,
        creditImpactTag: impactTag,
      ),
    );

    notifyListeners();
  }

  void _initCreditPurchaseDefaults() {
    _creditPurchases.add(
      CreditPurchaseRecord(
        id: 'cp_default_01',
        merchantOrItemName: "Sipho's Corner Spaza (Diepsloot)",
        category: CreditPurchaseCategory.spazaInformal,
        purchaseAmount: 240.00,
        totalRepayable: 240.00,
        tenure: CreditRepaymentTenure.fourteenDaysZeroPercent,
        purchaseDate: DateTime.now().subtract(const Duration(days: 6)),
        dueDate: DateTime.now().add(const Duration(days: 8)),
        receiptVoucherCode: 'MOC-839210',
        scorePointsEarned: 15,
        isRepaid: false,
      ),
    );
  }
}

