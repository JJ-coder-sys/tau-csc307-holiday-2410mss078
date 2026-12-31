# App 2 — Smart Unit & CGPA Calculator

A two-tab **Android mobile app** built with Flutter (Android project in `android/`, application ID `com.obamomi.app2_unit_converter`). The web target is only used for previewing and screenshots.

Designed with a dark navy dashboard theme, cyan/teal accents and a responsive layout that becomes a two-column dashboard on wide screens.

Features:

1. **Unit Converter** — Temperature (°C / °F / K), Length and Weight conversions with category pills, FROM/TO dropdowns, live results, swap-units, clear and copy-result actions, quick-conversion tiles, a Show formula panel, a recent-conversions history and input validation.
2. **Quick CGPA Calculator** — add courses (title, credit units 1–6, grade A–F on the 5-point scale), see a GPA ring gauge, total units, quality points and degree classification update instantly, remove courses with Undo, view the colour-coded grade scale, reset the calculator, and optionally include previous CGPA/units to compute a cumulative CGPA.

## Screenshots

| Unit Converter | CGPA Calculator | CGPA Courses |
| --- | --- | --- |
| ![Unit Converter](screenshots/unit_converter.png) | ![CGPA Calculator](screenshots/cgpa_calculator.png) | ![CGPA Courses](screenshots/cgpa_courses.png) |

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

- `test/unit_converter_test.dart` — temperature, length and weight conversion maths, absolute-zero validation and number formatting.
- `test/gpa_calculator_test.dart` — GPA, CGPA and degree-classification boundaries.
- `test/widget_test.dart` — live conversion, invalid input, swapping units, adding/removing courses and form validation.
