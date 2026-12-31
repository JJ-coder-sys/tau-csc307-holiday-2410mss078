# App 3 — Personal Expense & Budget Tracker

A multi-screen **Android mobile app** built with Flutter for tracking daily income and spending (Android project in `android/`, application ID `com.obamomi.app3_expense_tracker`). The web target is only used for previewing and screenshots.

Designed with a clean fintech-style light UI: a greeting header, navy cards with colour accents, teal highlights, coloured top-expense cards, budget progress cards and a bottom navigation bar.

## Features

- **Home dashboard** with a greeting header, navy balance card (total balance, total income, total expenses), "Top 5 expenses" coloured category cards and a "Spend vs budget" grid with progress bars.
- **Add Transaction screen** pushed with `Navigator.push`: live amount preview, income/expense toggle, title, amount, category (Food, Transport, Data, Other), date picker (`showDatePicker`) and a fixed Save Transaction bar. Inputs are validated before saving.
- **Filters** by type (All / Income / Expense) and category, with a live "Showing X of Y" count and an empty state when nothing matches; "Clear filters" actions are available in the header and empty state.
- **Swipe-to-delete** using `Dismissible` with an Undo action in a `SnackBar`.
- **Bottom navigation:** Home, Budget (Budget Planner with total weekly budget and per-category cards), Activity (Spending Insights with category breakdown bars) and Menu (about card and feature list), plus an About bottom sheet.
- Comes with a few sample transactions so the dashboard, budgets, filters and list can be demonstrated immediately.

## Screenshots

| Home | Add Transaction | Filtered (Expense + Food) | Budget Planner |
| --- | --- | --- | --- |
| ![Home screen](screenshots/home_screen.png) | ![Add Transaction](screenshots/add_transaction.png) | ![Filtered transactions](screenshots/filtered_transactions.png) | ![Budget planner](screenshots/budget_planner.png) |

## Run

```bash
flutter pub get
flutter run
```

To run the web build: `flutter run -d chrome`.

## Tests

```bash
flutter test
```

- `test/expense_logic_test.dart` — summary totals, type/category filters, currency and date formatters.
- `test/widget_test.dart` — summary and sample data, adding a transaction through the pushed screen, form validation, filtering and swipe-to-delete with Undo.
