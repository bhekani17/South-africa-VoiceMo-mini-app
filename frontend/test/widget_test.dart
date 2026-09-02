import 'package:flutter_test/flutter_test.dart';
import 'package:momo_credit_score/main.dart';
import 'package:momo_credit_score/state/app_state.dart';
import 'package:momo_credit_score/models/bill_model.dart';

void main() {
  testWidgets('MoCreditApp renders 5-tab navigation and authenticated consumer view', (WidgetTester tester) async {
    await tester.pumpWidget(const MoCreditApp());
    await tester.pumpAndSettle();

    // Verify MoMo Header and Wallet balance
    expect(find.text('MOCREDIT'), findsWidgets);
    expect(find.text('MoMo Wallet Balance'), findsOneWidget);
    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Credit Hub'), findsOneWidget);
    expect(find.text('Spend Limit'), findsWidgets);
    expect(find.text('Pay Bills'), findsOneWidget);
    expect(find.text('Profile'), findsOneWidget);

    // Switch to Credit Hub Tab
    await tester.tap(find.text('Credit Hub'));
    await tester.pumpAndSettle();

    expect(find.text('MOCREDIT Health Hub'), findsOneWidget);
    expect(find.text('Scoring Factors (0–100%)'), findsOneWidget);

    // Switch to Spend Limit Tab
    await tester.tap(find.text('Spend Limit').first);
    await tester.pumpAndSettle();

    expect(find.text('Available to Spend'), findsWidgets);
    expect(find.text('MoMo Credit Line & Overdraft'), findsOneWidget);

    // Switch to Pay Bills Tab
    await tester.tap(find.text('Pay Bills'));
    await tester.pumpAndSettle();

    expect(find.text('Pay Bills & Services'), findsOneWidget);
    expect(find.text('Eskom Prepaid Electricity'), findsOneWidget);

    // Switch to Profile Tab
    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();

    expect(find.text('Consumer Profile'), findsOneWidget);
    expect(find.text('Account & Credit Settings'), findsOneWidget);
  });

  test('AppState score calculation, loan application, and bill payment work accurately', () async {
    final state = AppState();

    // Default user starting score
    expect(state.calculatedScore, 680);
    expect(state.currentTier.name, 'Gold');
    expect(state.walletBalance, 2450.00);

    // Toggle a score simulator booster (+35 pts)
    final booster = state.simulatorActions.first;
    state.toggleBooster(booster.id);
    expect(state.calculatedScore, 715);
    expect(state.scoreBoostTotal, 35);

    // Pay Eskom bill
    final eskomService = BillServiceItem.defaultServices.first;
    final billPaid = state.payBill(eskomService, '0714 5892 119', 200.0);
    expect(billPaid, true);
    expect(state.walletBalance, 2250.00);
    expect(state.paidBills.length, 1);
    expect(state.paidBills.first.generatedToken, isNotNull);

    // Apply for R1,000 Micro-Advance
    final loanApplied = await state.applyForLoan(1000.0, 30);
    expect(loanApplied, true);
    expect(state.walletBalance, 3250.00);
    expect(state.activeLoans.length, 1);
    expect(state.activeLoans.first.principal, 1000.0);

    // Settle Loan in Full
    final loanId = state.activeLoans.first.id;
    final loanRepaid = await state.repayLoan(loanId);
    expect(loanRepaid, true);
    expect(state.activeLoans.first.status.name, 'repaid');

    // AI Financial Advisor & Informal Merchant tests
    expect(state.spendingCategories.isNotEmpty, true);
    expect(state.informalMerchants.isNotEmpty, true);
    expect(state.totalInformalMerchantScoreBonus, greaterThan(0));

    // Invest in RSA Retail Savings Bonds
    final startingScore = state.calculatedScore;
    final rsaBond = state.investments.first.product;
    final initialWallet = state.walletBalance;
    final investSuccess = state.investInProduct(rsaBond, 500.0);
    expect(investSuccess, true);
    expect(state.walletBalance, initialWallet - 500.0);
    expect(state.calculatedScore, startingScore + rsaBond.scoreBoostPoints);

    // AI Chat interaction
    state.sendAiAdvisorPrompt('How does Spaza shopping boost my credit score?');
    expect(state.aiChatHistory.length, greaterThanOrEqualTo(2));
    expect(state.aiChatHistory.last.text.contains('Spaza'), true);
  });
}
