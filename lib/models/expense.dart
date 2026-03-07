class Expense {
  final String title;
  final double amount;
  final String paymentMethod;
  final DateTime date;

  Expense({
    required this.title,
    required this.amount,
    required this.paymentMethod,
    required this.date,
  });
    Expense copyWith({
    String? title,
    double? amount,
    String? paymentMethod,
    DateTime? date,
  }) {
    return Expense(
      title: title ?? this.title,
      amount: amount ?? this.amount,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      date: date ?? this.date,
    );
  }
}