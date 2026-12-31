# App 3 — Personal Expense & Budget Tracker

A multi-screen **Android mobile app** built with Flutter for tracking daily income and spending (Android project in `android/`, application ID `com.obamomi.app3_expense_tracker`). The web target is only used for previewing and screenshots.

## Features

- **Home screen** with a summary card (remaining balance, total income, total expenses) and a scrollable `ListView.builder` of transactions.
- **Add Transaction screen** pushed with `Navigator.push`: income/expense toggle, title, amount, category (Food, Transport, Data, Other) and a date picker (`showDatePicker`). Inputs are validated before saving.
- **Filters** by type (All / Income / Expense) and category, with a live "Showing X of Y" count and an empty state when nothing matches.
- **Swipe-to-delete** using `Dismissible` with an Undo action in a `SnackBar`.
- Comes with a few sample transactions so the summary, filters and list can be demonstrated immediately.

## Screenshots

| Home | Add Transaction | Filtered (Expense + Food) |
| --- | --- | --- |
| ![Home screen](screenshots/home_screen.png) | ![Add Transaction](screenshots/add_transaction.png) | ![Filtered transactions](screenshots/filtered_transactions.png) |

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
