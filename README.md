# TAU-CSC 307 Holiday Practical Assignment — Flutter Apps

**Student:** John Oreoluwa Obamomi  
**Matric No.:** 2410MSS078  
**Department:** Software Engineering  
**Course:** TAU-CSC 307 — Mobile App Development with Flutter (Harmattan Semester)  
**Flutter version:** Flutter 3.50.4 (stable) / Dart 3.14.4

> Software Engineering students are required to pick **two** of the four mobile apps.
> This repository contains **App 2 — Smart Unit & CGPA Calculator** and **App 3 — Personal Expense & Budget Tracker**.

**Platform:** Both apps are **Android mobile applications** built with Flutter. Each project contains a full Android Gradle setup (`android/` folder, `MainActivity.kt`, manifest and launcher icons), and running `flutter run` with an Android device or emulator installed launches the mobile app. The `web/` folder is only used to capture the screenshots in this repository and for an optional online preview; it is not the submission.

---

## Repository Structure

```text
tau-csc307-holiday-2410mss078/
├── README.md
├── app2_unit_converter/        # App 2: Smart Unit & CGPA Calculator
│   ├── lib/
│   │   ├── main.dart
│   │   ├── logic/
│   │   ├── models/
│   │   └── screens/
│   ├── test/
│   ├── screenshots/
│   └── ...
└── app3_expense_tracker/       # App 3: Personal Expense & Budget Tracker
    ├── lib/
    │   ├── main.dart
    │   ├── logic/
    │   ├── models/
    │   ├── screens/
    │   ├── utils/
    │   └── widgets/
    ├── test/
    ├── screenshots/
    └── ...
```

Each app is a complete, standalone Flutter project with its own `pubspec.yaml`, platform folders and default Flutter `.gitignore` (build output and `.dart_tool/` are not committed).

---

## App 2 — Smart Unit & CGPA Calculator

A two-tab utility app for students.

### Features

**Tab 1 — Unit Converter**
- Three conversion categories: **Temperature** (°C / °F / K), **Length** (m / ft / cm / km / mi / in) and **Weight** (kg / lb / g / oz).
- Live conversion as you type, with a swap-units button and clear button.
- Input validation for non-numeric input and temperatures below absolute zero.

**Tab 2 — Quick CGPA Calculator**
- Add a course with title, credit units (validated 1–6) and grade (A–F, Nigerian 5-point scale).
- GPA, total units, quality points and degree classification update dynamically.
- Remove any course; optionally add previous CGPA and units to compute a cumulative CGPA (CGPA).
- Form validation prevents empty titles, non-numeric or out-of-range units.

**Key widgets/concepts:** `StatefulWidget`, `TextEditingController`, `DropdownButton`, `SegmentedButton`, `TabBar`/`TabBarView`, `Form` validation, pure Dart logic classes.

### Screenshots

![App 2 — Unit Converter](app2_unit_converter/screenshots/unit_converter.png)

![App 2 — CGPA Calculator](app2_unit_converter/screenshots/cgpa_calculator.png)

### Run & Test

```bash
cd app2_unit_converter
flutter pub get
flutter run
flutter test
```

Unit tests cover the conversion maths and GPA/CGPA logic; widget tests cover live conversion, validation, adding/removing courses and unit swapping.

---

## App 3 — Personal Expense & Budget Tracker

A multi-screen app for tracking daily holiday spending.

### Features
- **Home screen:** summary card showing total income, total expenses and remaining balance, plus a scrollable list of transactions.
- **Add Transaction screen** (pushed with `Navigator.push`): title, amount, category (Food, Transport, Data, Other), Income/Expense toggle and date picker (`showDatePicker`).
- **Filtering:** filter transactions by type (All / Income / Expense) and by category; shows how many transactions match.
- **Swipe-to-delete:** dismiss a transaction with `Dismissible`; an Undo `SnackBar` restores it.
- Input validation for empty titles, non-numeric amounts and amounts less than or equal to zero.
- Clean empty-state UI when filters match nothing.
- The app starts with a few sample transactions so the summary and filters can be demonstrated immediately.

**Key widgets/concepts:** multi-screen navigation (`Navigator.push`/`pop`), `ListView.builder`, model class (`Transaction`), `Dismissible`, `SnackBar` with Undo, `showDatePicker`, `ChoiceChip` filters.

### Screenshots

![App 3 — Home Screen](app3_expense_tracker/screenshots/home_screen.png)

![App 3 — Add Transaction](app3_expense_tracker/screenshots/add_transaction.png)

![App 3 — Filtered Transactions](app3_expense_tracker/screenshots/filtered_transactions.png)

### Run & Test

```bash
cd app3_expense_tracker
flutter pub get
flutter run
flutter test
```

Unit tests cover summary totals, filters and formatters; widget tests cover adding a transaction, validation, filtering and swipe-to-delete with Undo.

---

## Bonus Work

- Unit and widget tests are included for **App 2** (as well as App 3) — see each app's `test/` folder.
- Screenshots in each app's `screenshots/` folder are captured from the running app.
