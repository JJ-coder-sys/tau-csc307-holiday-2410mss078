import '../models/transaction.dart';

class ExpenseSummary {
  const ExpenseSummary({
    required this.totalIncome,
    required this.totalExpenses,
  });

  final double totalIncome;
  final double totalExpenses;

  double get balance => totalIncome - totalExpenses;
}

ExpenseSummary summarizeTransactions(Iterable<Transaction> transactions) {
  var income = 0.0;
  var expenses = 0.0;
  for (final transaction in transactions) {
    if (transaction.isIncome) {
      income += transaction.amount;
    } else {
      expenses += transaction.amount;
    }
  }
  return ExpenseSummary(totalIncome: income, totalExpenses: expenses);
}

List<Transaction> filterTransactions(
  Iterable<Transaction> transactions, {
  TransactionType? type,
  TransactionCategory? category,
}) {
  return transactions.where((transaction) {
    final matchesType = type == null || transaction.type == type;
    final matchesCategory =
        category == null || transaction.category == category;
    return matchesType && matchesCategory;
  }).toList();
}
