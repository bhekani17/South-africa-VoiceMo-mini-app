enum LoanStatus {
  active,
  repaid,
  overdue,
}

class LoanCalculation {
  final double principal;
  final int days;
  final double interestRateMonthly;
  final double serviceFee;
  final double interestAmount;
  final double totalRepayable;
  final double weeklyInstallment;
  final DateTime dueDate;

  LoanCalculation({
    required this.principal,
    required this.days,
    required this.interestRateMonthly,
    required this.serviceFee,
    required this.interestAmount,
    required this.totalRepayable,
    required this.weeklyInstallment,
    required this.dueDate,
  });

  factory LoanCalculation.compute({
    required double principal,
    required int days,
    required double interestRateMonthly,
    double initiationFeeRate = 0.02, // 2% MoMo fee
  }) {
    final double serviceFee = (principal * initiationFeeRate).clamp(20.0, 150.0);
    final double interestFraction = (interestRateMonthly / 100.0) * (days / 30.0);
    final double interestAmount = principal * interestFraction;
    final double totalRepayable = principal + serviceFee + interestAmount;
    final double weeks = (days / 7.0).clamp(1.0, 52.0);
    final double weeklyInstallment = totalRepayable / weeks;
    final DateTime dueDate = DateTime.now().add(Duration(days: days));

    return LoanCalculation(
      principal: principal,
      days: days,
      interestRateMonthly: interestRateMonthly,
      serviceFee: serviceFee,
      interestAmount: interestAmount,
      totalRepayable: totalRepayable,
      weeklyInstallment: weeklyInstallment,
      dueDate: dueDate,
    );
  }
}

class ActiveLoan {
  final String id;
  final String title;
  final double principal;
  final double totalRepayable;
  double amountPaid;
  final DateTime disbursedAt;
  final DateTime dueDate;
  LoanStatus status;

  ActiveLoan({
    required this.id,
    required this.title,
    required this.principal,
    required this.totalRepayable,
    this.amountPaid = 0.0,
    required this.disbursedAt,
    required this.dueDate,
    this.status = LoanStatus.active,
  });

  double get remainingBalance => (totalRepayable - amountPaid).clamp(0.0, totalRepayable);
  int get daysRemaining => dueDate.difference(DateTime.now()).inDays.clamp(0, 365);
  double get progress => totalRepayable > 0 ? (amountPaid / totalRepayable).clamp(0.0, 1.0) : 1.0;
}
