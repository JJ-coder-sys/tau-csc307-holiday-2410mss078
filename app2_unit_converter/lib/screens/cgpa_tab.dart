import 'package:material_ui/material_ui.dart';

import '../logic/gpa_calculator.dart';
import '../models/course.dart';

class CgpaTab extends StatefulWidget {
  const CgpaTab({super.key});

  @override
  State<CgpaTab> createState() => _CgpaTabState();
}

class _CgpaTabState extends State<CgpaTab> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _unitsController = TextEditingController();
  final TextEditingController _previousCgpaController = TextEditingController();
  final TextEditingController _previousUnitsController = TextEditingController();

  final List<CourseResult> _courses = [];
  String _grade = 'A';

  @override
  void dispose() {
    _titleController.dispose();
    _unitsController.dispose();
    _previousCgpaController.dispose();
    _previousUnitsController.dispose();
    super.dispose();
  }

  void _addCourse() {
    final form = _formKey.currentState;
    if (form == null || !form.validate()) return;

    final course = CourseResult(
      title: _titleController.text.trim(),
      units: int.parse(_unitsController.text.trim()),
      grade: _grade,
    );

    setState(() {
      _courses.add(course);
      _titleController.clear();
      _unitsController.clear();
      _grade = 'A';
    });
    FocusScope.of(context).unfocus();
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text('${course.title} added to your courses.')),
      );
  }

  void _removeCourse(int index) {
    final removed = _courses[index];
    setState(() => _courses.removeAt(index));
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('${removed.title} removed.'),
          action: SnackBarAction(
            label: 'Undo',
            onPressed: () {
              setState(() => _courses.insert(index, removed));
            },
          ),
        ),
      );
  }

  double? _calculateCumulative() {
    final cgpaText = _previousCgpaController.text.trim();
    final unitsText = _previousUnitsController.text.trim();
    if (cgpaText.isEmpty || unitsText.isEmpty) return null;

    final previousCgpa = double.tryParse(cgpaText);
    final previousUnits = int.tryParse(unitsText);
    if (previousCgpa == null || previousUnits == null) return null;
    if (previousCgpa < 0 || previousCgpa > 5 || previousUnits <= 0) return null;

    return calculateCgpa(
      previousCgpa: previousCgpa,
      previousUnits: previousUnits,
      courses: _courses,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final summary = calculateGpa(_courses);
    final cgpa = _calculateCumulative();

    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 720),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Card(
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          'Add a course',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          key: const Key('courseTitleField'),
                          controller: _titleController,
                          textCapitalization: TextCapitalization.words,
                          decoration: const InputDecoration(
                            labelText: 'Course title',
                            hintText: 'e.g. Data Structures',
                            prefixIcon: Icon(Icons.book_outlined),
                          ),
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'Enter a course title.';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 12),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: TextFormField(
                                key: const Key('courseUnitsField'),
                                controller: _unitsController,
                                keyboardType: TextInputType.number,
                                decoration: const InputDecoration(
                                  labelText: 'Credit units',
                                  hintText: '1 - 6',
                                ),
                                validator: (value) {
                                  final text = value?.trim() ?? '';
                                  if (text.isEmpty) {
                                    return 'Enter units.';
                                  }
                                  final units = int.tryParse(text);
                                  if (units == null) {
                                    return 'Whole number only.';
                                  }
                                  if (units < 1 || units > 6) {
                                    return 'Units must be 1 - 6.';
                                  }
                                  return null;
                                },
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: InputDecorator(
                                decoration: const InputDecoration(
                                  labelText: 'Grade',
                                  contentPadding: EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 4,
                                  ),
                                ),
                                child: DropdownButtonHideUnderline(
                                  child: DropdownButton<String>(
                                    key: const Key('courseGradeDropdown'),
                                    value: _grade,
                                    isExpanded: true,
                                    items: availableGrades
                                        .map(
                                          (grade) => DropdownMenuItem<String>(
                                            value: grade,
                                            child: Text(
                                              '$grade (${gradePoints[grade]} pts)',
                                            ),
                                          ),
                                        )
                                        .toList(),
                                    onChanged: (value) {
                                      if (value != null) {
                                        setState(() => _grade = value);
                                      }
                                    },
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        FilledButton.icon(
                          key: const Key('addCourseButton'),
                          onPressed: _addCourse,
                          icon: const Icon(Icons.add_rounded),
                          label: const Text('Add Course'),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primaryContainer,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    children: [
                      Text(
                        'Current GPA',
                        style: theme.textTheme.labelLarge?.copyWith(
                          color: theme.colorScheme.onPrimaryContainer,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        summary.gpa.toStringAsFixed(2),
                        key: const Key('gpaValue'),
                        style: theme.textTheme.displayMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: theme.colorScheme.onPrimaryContainer,
                        ),
                      ),
                      Text(
                        _courses.isEmpty
                            ? 'Add courses to see your classification'
                            : degreeClassification(summary.gpa),
                        textAlign: TextAlign.center,
                        style: theme.textTheme.titleSmall?.copyWith(
                          color: theme.colorScheme.onPrimaryContainer,
                        ),
                      ),
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          Expanded(
                            child: _StatPill(
                              label: 'Total Units',
                              value: '${summary.totalUnits}',
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _StatPill(
                              label: 'Quality Points',
                              value: '${summary.qualityPoints}',
                            ),
                          ),
                          if (cgpa != null) ...[
                            const SizedBox(width: 10),
                            Expanded(
                              child: _StatPill(
                                label: 'CGPA',
                                value: cgpa.toStringAsFixed(2),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                ExpansionTile(
                  tilePadding: EdgeInsets.zero,
                  title: const Text('Include previous semester (optional)'),
                  subtitle: const Text(
                    'Add your previous CGPA and units to compute CGPA',
                  ),
                  childrenPadding: const EdgeInsets.only(bottom: 8),
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: TextFormField(
                            key: const Key('previousCgpaField'),
                            controller: _previousCgpaController,
                            keyboardType: const TextInputType.numberWithOptions(
                              decimal: true,
                            ),
                            decoration: const InputDecoration(
                              labelText: 'Previous CGPA',
                              hintText: '0.00 - 5.00',
                            ),
                            onChanged: (_) => setState(() {}),
                            validator: (value) {
                              final text = value?.trim() ?? '';
                              if (text.isEmpty) return null;
                              final cgpaValue = double.tryParse(text);
                              if (cgpaValue == null) {
                                return 'Enter a valid number.';
                              }
                              if (cgpaValue < 0 || cgpaValue > 5) {
                                return 'CGPA must be 0 - 5.';
                              }
                              return null;
                            },
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: TextFormField(
                            key: const Key('previousUnitsField'),
                            controller: _previousUnitsController,
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(
                              labelText: 'Previous units',
                              hintText: 'e.g. 45',
                            ),
                            onChanged: (_) => setState(() {}),
                            validator: (value) {
                              final text = value?.trim() ?? '';
                              if (text.isEmpty) return null;
                              final units = int.tryParse(text);
                              if (units == null) {
                                return 'Whole number only.';
                              }
                              if (units <= 0) {
                                return 'Units must be positive.';
                              }
                              return null;
                            },
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Text(
                      'Courses (${_courses.length})',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const Spacer(),
                    if (_courses.isNotEmpty)
                      Text(
                        'GPA updates automatically',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 8),
                if (_courses.isEmpty)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      vertical: 28,
                      horizontal: 16,
                    ),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      children: [
                        Icon(
                          Icons.menu_book_outlined,
                          size: 40,
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'No courses yet. Add your first course above.',
                          textAlign: TextAlign.center,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  )
                else
                  ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: _courses.length,
                    itemBuilder: (context, index) {
                      final course = _courses[index];
                      return Card(
                        elevation: 0,
                        margin: const EdgeInsets.only(bottom: 8),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor: theme.colorScheme.primaryContainer,
                            foregroundColor: theme.colorScheme.onPrimaryContainer,
                            child: Text(
                              course.grade,
                              style: const TextStyle(fontWeight: FontWeight.bold),
                            ),
                          ),
                          title: Text(course.title),
                          subtitle: Text(
                            '${course.units} units • ${course.gradePoint} pts/unit '
                            '• ${course.qualityPoints} quality points',
                          ),
                          trailing: IconButton(
                            key: ValueKey('removeCourse_$index'),
                            tooltip: 'Remove course',
                            icon: const Icon(Icons.delete_outline_rounded),
                            onPressed: () => _removeCourse(index),
                          ),
                        ),
                      );
                    },
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _StatPill extends StatelessWidget {
  const _StatPill({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface.withValues(alpha: 0.65),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        children: [
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              value,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
                color: theme.colorScheme.onPrimaryContainer,
              ),
            ),
          ),
          const SizedBox(height: 2),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              label,
              style: theme.textTheme.labelSmall?.copyWith(
                color: theme.colorScheme.onPrimaryContainer,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
