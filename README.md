# TAU-CSC 307 Holiday Practical Assignment — Flutter Apps

**Student:** OBAMOMI JOHN OREOLUWA  
**Matric No.:** 24/10MSS078  
**Department:** Software Engineering  
**Course:** TAU-CSC 307 — Mobile App Development with Flutter (Harmattan Semester)  
**Flutter version:** Flutter 3.50.4 (stable) / Dart 3.14.4

> This repository contains **App 2 — Smart Unit & CGPA Calculator** and **App 3 — Personal Expense & Budget Tracker**.

**Platform:** Both apps are **Android mobile applications** built with Flutter. Each project contains a full Android Gradle setup (`android/` folder, `MainActivity.kt`, manifest and launcher icons), and running `flutter run` with an Android device or emulator installed launches the mobile app.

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
│   │   ├── screens/
│   │   └── theme/
│   ├── test/
│   ├── screenshots/
│   └── ...
└── app3_expense_tracker/       # App 3: Personal Expense & Budget Tracker
    ├── lib/
    │   ├── main.dart
    │   ├── logic/
    │   ├── models/
    │   ├── screens/
    │   ├── theme/
    │   ├── utils/
    │   └── widgets/
    ├── test/
    ├── screenshots/
    └── ...
```

Each app is a complete, standalone Flutter project with its own `pubspec.yaml`, platform folders and default Flutter `.gitignore` (build output and `.dart_tool/` are not committed).

---

## App 2 — Smart Unit & CGPA Calculator

A two-tab utility app for students, redesigned with a dark navy dashboard theme, cyan/teal accents and a responsive layout.

### Features

**Tab 1 — Unit Converter**
- Three conversion categories (pill selector): **Temperature** (°C / °F / K), **Length** (m / ft / cm / km / mi / in) and **Weight** (kg / lb / g / oz).
- FROM/TO dropdowns with live conversion as you type, a swap-units button, clear button and copy-result button.
- **Quick conversions** grid for the active category, a **Show formula** panel with the formula or conversion factor, and a **Recent** conversions history.
- Input validation for non-numeric input and temperatures below absolute zero.

**Tab 2 — Quick CGPA Calculator**
- Add a course with title, credit units (validated 1–6) and grade (A–F, Nigerian 5-point scale).
- GPA ring gauge, total units, quality points and degree classification update dynamically as courses are added or removed.
- Course list with per-course grade badges, a colour-coded grade scale, remove-course Undo and a Reset button.
- Optionally add previous CGPA and units to compute a cumulative CGPA (CGPA).
- Form validation prevents empty titles, non-numeric or out-of-range units.
- Two-column dashboard on wide screens (form/courses on the left, GPA summary/about on the right) that stacks cleanly on phones.

**Key widgets/concepts:** `StatefulWidget`, `TextEditingController`, `DropdownButton`, `TabBar`/`TabBarView`, `Form` validation, `CustomPainter` (GPA ring), `LayoutBuilder` responsive layout, `ExpansionTile`, pure Dart logic classes.

### Screenshots

![App 2 — Unit Converter](app2_unit_converter/screenshots/unit_converter.png)

![App 2 — CGPA Calculator](app2_unit_converter/screenshots/cgpa_calculator.png)

![App 2 — CGPA Courses and Grade Scale](app2_unit_converter/screenshots/cgpa_courses.png)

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

A multi-screen app for tracking daily holiday spending, redesigned with a clean fintech-style light UI, navy cards with colour accents, teal highlights and a bottom navigation bar.

### Features
- **Home dashboard:** greeting header with avatar, quick actions and a navy balance card with total balance, total income and total expenses.
- **Top 5 expenses:** horizontally scrollable coloured cards ranking spending by category for the week.
- **Spend vs budget:** two-column budget cards with spending progress bars, amount left (or over budget) for Food, Transport, Data and Other.
- **Transactions:** filter by type (All / Income / Expense) and category with a live "Showing X of Y" count and an empty state when nothing matches, plus a scrollable transaction list.
- **Add Transaction screen** (pushed with `Navigator.push`): live amount preview, income/expense `SegmentedButton` toggle, title, amount, category (Food, Transport, Data, Other), date picker (`showDatePicker`) and a fixed Save Transaction bar.
- **Swipe-to-delete:** dismiss a transaction with `Dismissible`; an Undo `SnackBar` restores it.
- **Bottom navigation tabs:** Home, Budget (Budget Planner with total weekly budget and per-category progress), Activity (Spending Insights with category breakdown bars) and Menu (about + feature summary), plus an About bottom sheet.
- Input validation for empty titles, non-numeric amounts and amounts less than or equal to zero.
- The app starts with a few sample transactions so the dashboard, budgets and filters can be demonstrated immediately.

**Key widgets/concepts:** multi-screen navigation (`Navigator.push`/`pop`), `IndexedStack` bottom navigation, `SegmentedButton`, model class (`Transaction`), `Dismissible`, `SnackBar` with Undo, `showDatePicker`, `showModalBottomSheet`, `LayoutBuilder`/`Wrap` grids and custom filter pills.

### Screenshots

![App 3 — Home Screen](app3_expense_tracker/screenshots/home_screen.png)

![App 3 — Add Transaction](app3_expense_tracker/screenshots/add_transaction.png)

![App 3 — Filtered Transactions](app3_expense_tracker/screenshots/filtered_transactions.png)

![App 3 — Budget Planner](app3_expense_tracker/screenshots/budget_planner.png)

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
