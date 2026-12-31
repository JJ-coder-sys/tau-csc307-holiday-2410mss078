import '../models/course.dart';

class GpaSummary {
  const GpaSummary({
    required this.totalUnits,
    required this.qualityPoints,
    required this.gpa,
  });

  final int totalUnits;
  final int qualityPoints;
  final double gpa;
}

/// Calculates the GPA for the given list of courses.
GpaSummary calculateGpa(List<CourseResult> courses) {
  var totalUnits = 0;
  var qualityPoints = 0;
  for (final course in courses) {
    totalUnits += course.units;
    qualityPoints += course.qualityPoints;
  }
  final gpa = totalUnits == 0 ? 0.0 : qualityPoints / totalUnits;
  return GpaSummary(
    totalUnits: totalUnits,
    qualityPoints: qualityPoints,
    gpa: gpa,
  );
}

/// Combines a previous CGPA (with its units) and current courses to get a
/// cumulative GPA. Returns the current GPA when there is no previous data.
double calculateCgpa({
  required double previousCgpa,
  required int previousUnits,
  required List<CourseResult> courses,
}) {
  final current = calculateGpa(courses);
  final totalUnits = previousUnits + current.totalUnits;
  if (totalUnits == 0) return 0;
  final totalPoints = previousCgpa * previousUnits + current.qualityPoints;
  return totalPoints / totalUnits;
}

/// Maps a GPA on the 5-point scale to a degree classification.
String degreeClassification(double gpa) {
  if (gpa >= 4.5) return 'First Class';
  if (gpa >= 3.5) return 'Second Class Upper';
  if (gpa >= 2.4) return 'Second Class Lower';
  if (gpa >= 1.5) return 'Third Class';
  return 'Pass';
}
