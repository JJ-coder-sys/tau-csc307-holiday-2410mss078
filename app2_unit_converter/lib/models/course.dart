/// A single course entry used by the CGPA calculator.
class CourseResult {
  const CourseResult({
    required this.title,
    required this.units,
    required this.grade,
  });

  final String title;
  final int units;
  final String grade;

  int get gradePoint => gradePoints[grade] ?? 0;
  int get qualityPoints => units * gradePoint;
}

/// Nigerian 5-point grading scale.
const Map<String, int> gradePoints = {
  'A': 5,
  'B': 4,
  'C': 3,
  'D': 2,
  'E': 1,
  'F': 0,
};

const List<String> availableGrades = ['A', 'B', 'C', 'D', 'E', 'F'];
