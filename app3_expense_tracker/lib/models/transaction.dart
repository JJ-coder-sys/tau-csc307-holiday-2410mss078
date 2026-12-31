enum TransactionType { income, expense }

extension TransactionTypeLabel on TransactionType {
  String get label => switch (this) {
        TransactionType.income => 'Income',
        TransactionType.expense => 'Expense',
      };
}

enum TransactionCategory { food, transport, data, other }

extension TransactionCategoryLabel on TransactionCategory {
  String get label => switch (this) {
        TransactionCategory.food => 'Food',
        TransactionCategory.transport => 'Transport',
        TransactionCategory.data => 'Data',
        TransactionCategory.other => 'Other',
      };
}

/// A single income or expense entry.
class Transaction {
  const Transaction({
    required this.id,
    required this.title,
    required this.amount,
    required this.category,
    required this.type,
    required this.date,
  });

  final int id;
  final String title;
  final double amount;
  final TransactionCategory category;
  final TransactionType type;
  final DateTime date;

  bool get isIncome => type == TransactionType.income;
  bool get isExpense => type == TransactionType.expense;

  /// Signed amount used by summary calculations.
  double get signedAmount => isIncome ? amount : -amount;
}
