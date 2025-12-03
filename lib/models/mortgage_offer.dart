class MortgageOffer {
  final String id;
  final String bank;
  final double annualRate;
  final int termYears;
  final double initialPaymentPercent;
  final double monthlyPayment;
  final String programType;

  const MortgageOffer({
    required this.id,
    required this.bank,
    required this.annualRate,
    required this.termYears,
    required this.initialPaymentPercent,
    required this.monthlyPayment,
    required this.programType,
  });
}

