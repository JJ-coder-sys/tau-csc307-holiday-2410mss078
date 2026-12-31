import 'package:flutter_test/flutter_test.dart';

import 'package:app2_unit_converter/logic/gpa_calculator.dart';
import 'package:app2_unit_converter/models/course.dart';

void main() {
  group('calculateGpa', () {
    test('returns zero for an empty course list', () {
      final summary = calculateGpa([]);
      expect(summary.totalUnits, 0);
      expect(summary.qualityPoints, 0);
      expect(summary.gpa, 0);
    });

    test('computes a weighted GPA correctly', () {
      final courses = [
        const CourseResult(title: 'Data Structures', units: 3, grade: 'A'),
        const CourseResult(title: 'Operating Systems', units: 2, grade: 'B'),
        const CourseResult(title: 'Discrete Maths', units: 3, grade: 'C'),
      ];
      final summary = calculateGpa(courses);

      // (3*5) + (2*4) + (3*3) = 15 + 8 + 9 = 32 points over 8 units.
      expect(summary.totalUnits, 8);
      expect(summary.qualityPoints, 32);
      expect(summary.gpa, closeTo(4.0, 0.0001));
    });

    test('a fail grade contributes zero quality points', () {
      final courses = [
        const CourseResult(title: 'Physics', units: 4, grade: 'F'),
      ];
      final summary = calculateGpa(courses);
      expect(summary.totalUnits, 4);
      expect(summary.qualityPoints, 0);
      expect(summary.gpa, 0);
    });
  });

  group('calculateCgpa', () {
    test('combines previous CGPA with current courses', () {
      final courses = [
        const CourseResult(title: 'Algorithms', units: 5, grade: 'A'),
      ];
      // Previous: 4.0 * 10 units = 40 points. Current: 5 * 5 = 25 points.
      // Total: 65 / 15 = 4.3333...
      final cgpa = calculateCgpa(
        previousCgpa: 4.0,
        previousUnits: 10,
        courses: courses,
      );
      expect(cgpa, closeTo(65 / 15, 0.0001));
    });

    test('falls back to current GPA when no previous units exist', () {
      final courses = [
        const CourseResult(title: 'Algorithms', units: 5, grade: 'B'),
      ];
      final cgpa = calculateCgpa(
        previousCgpa: 0,
        previousUnits: 0,
        courses: courses,
      );
      expect(cgpa, closeTo(4.0, 0.0001));
    });
  });

  group('degreeClassification', () {
    test('maps GPA boundaries to the right class', () {
      expect(degreeClassification(4.5), 'First Class');
      expect(degreeClassification(4.49), 'Second Class Upper');
      expect(degreeClassification(3.5), 'Second Class Upper');
      expect(degreeClassification(3.49), 'Second Class Lower');
      expect(degreeClassification(2.4), 'Second Class Lower');
      expect(degreeClassification(2.39), 'Third Class');
      expect(degreeClassification(1.5), 'Third Class');
      expect(degreeClassification(1.49), 'Pass');
    });
  });

  test('grade points follow the 5-point scale', () {
    expect(gradePoints, {
      'A': 5,
      'B': 4,
      'C': 3,
      'D': 2,
      'E': 1,
      'F': 0,
    });
  });
}
