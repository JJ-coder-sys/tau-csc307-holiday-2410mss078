import 'package:material_ui/material_ui.dart';

import '../models/transaction.dart';
import '../theme/app_theme.dart';

extension TransactionCategoryStyle on TransactionCategory {
  IconData get icon => switch (this) {
    TransactionCategory.food => Icons.restaurant_rounded,
    TransactionCategory.transport => Icons.directions_bus_rounded,
    TransactionCategory.data => Icons.wifi_rounded,
    TransactionCategory.other => Icons.receipt_long_rounded,
  };

  Color get color => switch (this) {
    TransactionCategory.food => ExpenseColors.orange,
    TransactionCategory.transport => ExpenseColors.blue,
    TransactionCategory.data => ExpenseColors.teal,
    TransactionCategory.other => const Color(0xFF8E7CF5),
  };

  /// Sample weekly budget used by the dashboard.
  double get weeklyBudget => switch (this) {
    TransactionCategory.food => 15000,
    TransactionCategory.transport => 5000,
    TransactionCategory.data => 5000,
    TransactionCategory.other => 10000,
  };
}
