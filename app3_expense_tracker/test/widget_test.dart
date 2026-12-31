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
}
