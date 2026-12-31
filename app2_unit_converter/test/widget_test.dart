import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:app2_unit_converter/main.dart';

void main() {
  testWidgets('converts Celsius to Fahrenheit live', (tester) async {
    await tester.pumpWidget(const SmartStudentApp());

    expect(find.text('Converter'), findsOneWidget);

    await tester.enterText(find.byKey(const Key('converterInput')), '100');
    await tester.pump();

    expect(find.byKey(const Key('converterResult')), findsOneWidget);
    expect(find.text('212 °F'), findsOneWidget);
  });

  testWidgets('shows a validation message for invalid input', (tester) async {
    await tester.pumpWidget(const SmartStudentApp());

    await tester.enterText(find.byKey(const Key('converterInput')), 'abc');
    await tester.pump();

    expect(find.text('Please enter a valid number.'), findsWidgets);
  });

  testWidgets('adds courses and calculates GPA on the CGPA tab', (
    tester,
  ) async {
    await tester.pumpWidget(const SmartStudentApp());

    await tester.tap(find.text('CGPA'));
    await tester.pumpAndSettle();

    expect(find.text('Add a course'), findsOneWidget);
    expect(find.byKey(const Key('gpaValue')), findsOneWidget);
    expect(find.text('0.00'), findsOneWidget);

    await tester.enterText(
      find.byKey(const Key('courseTitleField')),
      'Data Structures',
    );
    await tester.enterText(find.byKey(const Key('courseUnitsField')), '3');
    await tester.tap(find.byKey(const Key('addCourseButton')));
    await tester.pumpAndSettle();

    expect(find.text('Data Structures'), findsOneWidget);
    expect(find.text('5.00'), findsOneWidget);
    expect(find.text('First Class'), findsOneWidget);

    // Remove the course again and ensure the GPA resets.
    final removeButton = find.byKey(const ValueKey('removeCourse_0'));
    await tester.ensureVisible(removeButton);
    await tester.pumpAndSettle();
    await tester.tap(removeButton);
    await tester.pumpAndSettle();
    expect(find.text('0.00'), findsOneWidget);
  });

  testWidgets('rejects empty and out-of-range course units', (tester) async {
    await tester.pumpWidget(const SmartStudentApp());

    await tester.tap(find.text('CGPA'));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('addCourseButton')));
    await tester.pumpAndSettle();
    expect(find.text('Enter a course title.'), findsOneWidget);
    expect(find.text('Enter units.'), findsOneWidget);

    await tester.enterText(
      find.byKey(const Key('courseTitleField')),
      'Software Engineering',
    );
    await tester.enterText(find.byKey(const Key('courseUnitsField')), '9');
    await tester.tap(find.byKey(const Key('addCourseButton')));
    await tester.pumpAndSettle();
    expect(find.text('Units must be 1 - 6.'), findsOneWidget);
  });

  testWidgets('swapping units swaps the conversion direction', (tester) async {
    await tester.pumpWidget(const SmartStudentApp());

    await tester.enterText(find.byKey(const Key('converterInput')), '32');
    await tester.pump();
    expect(find.text('89.6 °F'), findsOneWidget);

    await tester.tap(find.byKey(const Key('swapUnitsButton')));
    await tester.pump();
    expect(find.text('0 °C'), findsOneWidget);
  });
}
