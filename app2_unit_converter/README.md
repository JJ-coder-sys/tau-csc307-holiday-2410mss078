# App 2 — Smart Unit & CGPA Calculator

A two-tab **Android mobile app** built with Flutter (Android project in `android/`, application ID `com.obamomi.app2_unit_converter`). The web target is only used for previewing and screenshots.

Features:

1. **Unit Converter** — Temperature (°C / °F / K), Length and Weight conversions with live results, a swap-units button and input validation.
2. **Quick CGPA Calculator** — add courses (title, credit units 1–6, grade A–F on the 5-point scale), see GPA, total units, quality points and degree classification update instantly, remove courses, and optionally include previous CGPA/units to compute a cumulative CGPA.

## Screenshots

| Unit Converter | CGPA Calculator |
| --- | --- |
| ![Unit Converter](screenshots/unit_converter.png) | ![CGPA Calculator](screenshots/cgpa_calculator.png) |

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
