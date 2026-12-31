import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:app3_expense_tracker/main.dart';

void main() {
  testWidgets('shows summary totals and sample transactions', (tester) async {
    await tester.pumpWidget(const ExpenseTrackerApp());

    expect(find.text('Expense Tracker'), findsOneWidget);
    expect(find.text('\u20a635,800.00'), findsOneWidget);
    expect(find.text('\u20a650,000.00'), findsOneWidget);
    expect(find.text('\u20a614,200.00'), findsOneWidget);
    expect(find.text('Holiday Allowance'), findsOneWidget);
    expect(find.text('Groceries'), findsOneWidget);
  });

  testWidgets('adds a new transaction from the pushed screen', (tester) async {
    await tester.pumpWidget(const ExpenseTrackerApp());

    await tester.tap(find.byKey(const Key('addTransactionFab')));
    await tester.pumpAndSettle();

    expect(find.text('Add Transaction'), findsWidgets);

    await tester.enterText(
      find.byKey(const Key('transactionTitleField')),
      'New Textbook',
    );
    await tester.enterText(
      find.byKey(const Key('transactionAmountField')),
      '2500',
    );
    await tester.tap(find.byKey(const Key('saveTransactionButton')));
    await tester.pumpAndSettle();

    expect(find.text('New Textbook'), findsOneWidget);
    expect(find.text('\u20a633,300.00'), findsOneWidget);
    expect(find.text('\u20a616,700.00'), findsOneWidget);
  });

  testWidgets('validates empty title and invalid amount', (tester) async {
    await tester.pumpWidget(const ExpenseTrackerApp());

    await tester.tap(find.byKey(const Key('addTransactionFab')));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('saveTransactionButton')));
    await tester.pumpAndSettle();

    expect(find.text('Enter a title.'), findsOneWidget);
    expect(find.text('Enter an amount.'), findsOneWidget);

    await tester.enterText(
      find.byKey(const Key('transactionTitleField')),
      'Snacks',
    );
    await tester.enterText(
      find.byKey(const Key('transactionAmountField')),
      '0',
    );
    await tester.tap(find.byKey(const Key('saveTransactionButton')));
    await tester.pumpAndSettle();

    expect(find.text('Amount must be greater than zero.'), findsOneWidget);
  });

  testWidgets('filters transactions by type and category', (tester) async {
    await tester.pumpWidget(const ExpenseTrackerApp());

    Future<void> tapFilter(Key key) async {
      final finder = find.byKey(key);
      await tester.ensureVisible(finder);
      await tester.pumpAndSettle();
      await tester.tap(finder);
      await tester.pumpAndSettle();
    }

    await tapFilter(const Key('typeFilter_income'));
    expect(find.text('Holiday Allowance'), findsOneWidget);
    expect(find.text('Groceries'), findsNothing);

    await tapFilter(const Key('typeFilter_all'));
    await tapFilter(const ValueKey('categoryFilter_food'));
    expect(find.text('Lunch at Cafeteria'), findsOneWidget);
    expect(find.text('Groceries'), findsOneWidget);
    expect(find.text('Bus Fare'), findsNothing);

    await tapFilter(const Key('typeFilter_income'));
    expect(find.text('No transactions match your filters.'), findsOneWidget);
  });

  testWidgets('swipe-to-delete removes a transaction and Undo restores it', (
    tester,
  ) async {
    await tester.pumpWidget(const ExpenseTrackerApp());

    final lunchTile = find.text('Lunch at Cafeteria');
    await tester.ensureVisible(lunchTile);
    await tester.pumpAndSettle();
    await tester.drag(lunchTile, const Offset(-500, 0));
    await tester.pumpAndSettle();

    expect(find.text('Lunch at Cafeteria'), findsNothing);
    expect(find.text('Undo'), findsOneWidget);

    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();

    expect(find.text('Lunch at Cafeteria'), findsOneWidget);
  });

  testWidgets('budget cards open category sheet and apply filters', (
    tester,
  ) async {
    await tester.pumpWidget(const ExpenseTrackerApp());

    Future<void> tapVisible(Finder finder) async {
      await tester.ensureVisible(finder);
      await tester.pumpAndSettle();
      await tester.tap(finder);
      await tester.pumpAndSettle();
    }

    final foodCard = find.byKey(const ValueKey('homeBudget_food'));
    await tapVisible(foodCard);

    expect(find.text('Food spending'), findsOneWidget);
    expect(find.text('Transactions (2)'), findsOneWidget);
    expect(
      tester.widget<Text>(find.byKey(const Key('categorySheetSpent'))).data,
      '\u20a611,000.00',
    );

    await tapVisible(find.byKey(const Key('categorySheetFilterButton')));

    expect(find.text('Food spending'), findsNothing);
    expect(find.text('Food filter applied.'), findsOneWidget);
    expect(find.text('Lunch at Cafeteria'), findsOneWidget);
    expect(find.text('Groceries'), findsOneWidget);
    expect(find.text('Bus Fare'), findsNothing);
  });

  testWidgets('top expense cards and budget tab cards open category sheet', (
    tester,
  ) async {
    await tester.pumpWidget(const ExpenseTrackerApp());

    Future<void> tapVisible(Finder finder) async {
      await tester.ensureVisible(finder);
      await tester.pumpAndSettle();
      await tester.tap(finder);
      await tester.pumpAndSettle();
    }

    await tapVisible(find.byKey(const ValueKey('topExpense_transport')));

    expect(find.text('Transport spending'), findsOneWidget);
    expect(find.text('Transactions (1)'), findsOneWidget);
    expect(
      tester.widget<Text>(find.byKey(const Key('categorySheetSpent'))).data,
      '\u20a61,200.00',
    );

    await tapVisible(find.byKey(const Key('closeCategorySheet')));
    expect(find.text('Transport spending'), findsNothing);

    await tapVisible(find.text('Budget'));
    await tapVisible(find.byKey(const ValueKey('budgetTab_data')));
    expect(find.text('Data spending'), findsOneWidget);

    await tapVisible(find.byKey(const Key('categorySheetFilterButton')));
    expect(find.text('Data filter applied.'), findsOneWidget);
    expect(find.text('Mobile Data Top-up'), findsOneWidget);
    expect(find.text('Bus Fare'), findsNothing);
  });

  testWidgets('My Balances opens breakdown and insights button switches tab', (
    tester,
  ) async {
    await tester.pumpWidget(const ExpenseTrackerApp());

    await tester.tap(find.byKey(const Key('myBalancesButton')));
    await tester.pumpAndSettle();

    expect(find.text('Balance breakdown'), findsOneWidget);
    expect(find.text('Open spending insights'), findsOneWidget);

    await tester.tap(find.byKey(const Key('openInsightsButton')));
    await tester.pumpAndSettle();

    expect(find.text('Balance breakdown'), findsNothing);
    expect(find.text('Spending Insights'), findsOneWidget);
  });

  testWidgets('Activity category rows open category sheet', (tester) async {
    await tester.pumpWidget(const ExpenseTrackerApp());

    await tester.tap(find.text('Activity'));
    await tester.pumpAndSettle();

    final otherRow = find.byKey(const ValueKey('activityCategory_other'));
    await tester.ensureVisible(otherRow);
    await tester.pumpAndSettle();
    await tester.tap(otherRow);
    await tester.pumpAndSettle();

    expect(find.text('Other spending'), findsOneWidget);
    expect(find.text('Transactions (1)'), findsOneWidget);
    expect(find.text('Holiday Allowance'), findsWidgets);

    await tester.tap(find.byKey(const Key('closeCategorySheet')));
    await tester.pumpAndSettle();
    expect(find.text('Other spending'), findsNothing);
  });

  testWidgets('Add screen category and type buttons save selected values', (
    tester,
  ) async {
    await tester.pumpWidget(const ExpenseTrackerApp());

    await tester.tap(find.byKey(const Key('addTransactionFab')));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('transactionCategoryDropdown')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Transport').last);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Income'));
    await tester.pumpAndSettle();
    expect(find.text('Income preview'), findsOneWidget);

    await tester.enterText(
      find.byKey(const Key('transactionTitleField')),
      'Transport Refund',
    );
    await tester.enterText(
      find.byKey(const Key('transactionAmountField')),
      '1000',
    );
    await tester.tap(find.byKey(const Key('saveTransactionButton')));
    await tester.pumpAndSettle();

    expect(find.text('Transport Refund'), findsOneWidget);
    expect(find.text('\u20a636,800.00'), findsOneWidget);
  });

  testWidgets('clear filters shows feedback when filters are active', (
    tester,
  ) async {
    await tester.pumpWidget(const ExpenseTrackerApp());

    await tester.tap(find.text('Activity'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Home'));
    await tester.pumpAndSettle();

    final foodFilter = find.byKey(const ValueKey('categoryFilter_food'));
    await tester.ensureVisible(foodFilter);
    await tester.pumpAndSettle();
    await tester.tap(foodFilter);
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Clear filters'));
    await tester.pumpAndSettle();

    expect(find.text('Filters cleared.'), findsOneWidget);
    expect(find.text('Lunch at Cafeteria'), findsOneWidget);
    expect(find.text('Bus Fare'), findsOneWidget);
  });
}
