import 'package:flutter_test/flutter_test.dart';

import 'package:app3_expense_tracker/logic/expense_logic.dart';
import 'package:app3_expense_tracker/models/transaction.dart';
import 'package:app3_expense_tracker/utils/formatters.dart';

void main() {
  final transactions = [
    Transaction(
      id: 1,
      title: 'Allowance',
      amount: 50000,
      category: TransactionCategory.other,
      type: TransactionType.income,
      date: DateTime(2026, 12, 20),
    ),
    Transaction(
      id: 2,
      title: 'Lunch',
      amount: 3500,
      category: TransactionCategory.food,
      type: TransactionType.expense,
      date: DateTime(2026, 12, 21),
    ),
    Transaction(
      id: 3,
      title: 'Bus Fare',
      amount: 1200,
      category: TransactionCategory.transport,
      type: TransactionType.expense,
      date: DateTime(2026, 12, 22),
    ),
    Transaction(
      id: 4,
      title: 'Groceries',
      amount: 7500,
      category: TransactionCategory.food,
      type: TransactionType.expense,
      date: DateTime(2026, 12, 23),
    ),
  ];

  group('summarizeTransactions', () {
    test('totals income, expenses and balance', () {
      final summary = summarizeTransactions(transactions);
      expect(summary.totalIncome, 50000);
      expect(summary.totalExpenses, 12200);
      expect(summary.balance, 37800);
    });

    test('empty list gives zero totals', () {
      final summary = summarizeTransactions([]);
      expect(summary.totalIncome, 0);
      expect(summary.totalExpenses, 0);
      expect(summary.balance, 0);
    });
  });

  group('filterTransactions', () {
    test('filters by type', () {
      final income = filterTransactions(
        transactions,
        type: TransactionType.income,
      );
      expect(income.map((t) => t.title), ['Allowance']);

      final expenses = filterTransactions(
        transactions,
        type: TransactionType.expense,
      );
      expect(expenses.length, 3);
    });

    test('filters by category', () {
      final food = filterTransactions(
        transactions,
        category: TransactionCategory.food,
      );
      expect(food.map((t) => t.title), ['Lunch', 'Groceries']);
    });

    test('filters by type and category together', () {
      final result = filterTransactions(
        transactions,
        type: TransactionType.income,
        category: TransactionCategory.food,
      );
      expect(result, isEmpty);
    });
  });

  group('formatters', () {
    test('formatCurrency adds Naira sign and separators', () {
      expect(formatCurrency(0), '\u20a60.00');
      expect(formatCurrency(1234567.5), '\u20a61,234,567.50');
      expect(formatCurrency(-400), '-\u20a6400.00');
    });

    test('formatDate pads day and month', () {
      expect(formatDate(DateTime(2026, 1, 5)), '05/01/2026');
      expect(formatDate(DateTime(2026, 12, 31)), '31/12/2026');
    });
  });
}
