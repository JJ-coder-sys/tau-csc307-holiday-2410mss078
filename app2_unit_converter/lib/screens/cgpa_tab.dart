import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../logic/gpa_calculator.dart';
import '../models/course.dart';
import '../theme/app_theme.dart';

Color _gradeColor(String grade) {
  return switch (grade) {
    'A' => AppColors.green,
    'B' => AppColors.teal,
    'C' => AppColors.cyan,
    'D' => AppColors.amber,
    'E' => const Color(0xFFFF9F68),
    _ => AppColors.coral,
  };
}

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
  final TextEditingController _previousUnitsController =
      TextEditingController();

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

  void _resetAll() {
    setState(() {
      _courses.clear();
      _titleController.clear();
      _unitsController.clear();
      _previousCgpaController.clear();
      _previousUnitsController.clear();
      _grade = 'A';
    });
    FocusScope.of(context).unfocus();
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(const SnackBar(content: Text('Calculator reset.')));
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
    final summary = calculateGpa(_courses);
    final cgpa = _calculateCumulative();

    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= 720;
        final summaryCard = _buildSummaryCard(summary, cgpa);
        final formCard = _buildFormCard();
        final coursesCard = _buildCoursesCard();
        final gradeScaleCard = _buildGradeScaleCard();
        final previousCard = _buildPreviousCard();
        final tipCard = _buildTipCard();
        final aboutCard = _buildAboutCard();
        final resetButton = _buildResetButton();
        final left = Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            formCard,
            const SizedBox(height: 14),
            coursesCard,
            const SizedBox(height: 14),
            gradeScaleCard,
            const SizedBox(height: 14),
            previousCard,
            const SizedBox(height: 14),
            tipCard,
          ],
        );
        final right = Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            summaryCard,
            const SizedBox(height: 14),
            aboutCard,
            const SizedBox(height: 14),
            resetButton,
          ],
        );

        return Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1100),
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 28),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _buildHeader(),
                  const SizedBox(height: 16),
                  if (wide)
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(flex: 7, child: left),
                        const SizedBox(width: 16),
                        Expanded(flex: 5, child: right),
                      ],
                    )
                  else ...[
                    summaryCard,
                    const SizedBox(height: 14),
                    formCard,
                    const SizedBox(height: 14),
                    coursesCard,
                    const SizedBox(height: 14),
                    gradeScaleCard,
                    const SizedBox(height: 14),
                    previousCard,
                    const SizedBox(height: 14),
                    tipCard,
                    const SizedBox(height: 14),
                    aboutCard,
                    const SizedBox(height: 14),
                    resetButton,
                  ],
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildHeader() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        const Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'CGPA Calculator',
                style: TextStyle(
                  color: AppColors.text,
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.4,
                ),
              ),
              SizedBox(height: 4),
              Text(
                'Calculate your academic performance',
                style: TextStyle(
                  color: AppColors.muted,
                  fontSize: 12.5,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 10),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.border),
          ),
          child: const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.shield_outlined, size: 14, color: AppColors.green),
              SizedBox(width: 5),
              Text(
                '5.0 scale',
                style: TextStyle(
                  color: AppColors.muted,
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildFormCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.2),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: AppColors.teal.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: AppColors.teal.withValues(alpha: 0.3),
                    ),
                  ),
                  child: const Icon(
                    Icons.menu_book_rounded,
                    size: 19,
                    color: AppColors.teal,
                  ),
                ),
                const SizedBox(width: 11),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Add a course',
                        style: TextStyle(
                          color: AppColors.text,
                          fontSize: 15.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      SizedBox(height: 2),
                      Text(
                        'Enter your courses to calculate GPA',
                        style: TextStyle(
                          color: AppColors.muted,
                          fontSize: 11.5,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            TextFormField(
              key: const Key('courseTitleField'),
              controller: _titleController,
              textCapitalization: TextCapitalization.words,
              style: const TextStyle(
                color: AppColors.text,
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
              decoration: const InputDecoration(
                labelText: 'Course title',
                hintText: 'e.g. Data Structures',
                prefixIcon: Icon(Icons.book_outlined, size: 19),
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
                    style: const TextStyle(
                      color: AppColors.text,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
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
                const SizedBox(width: 10),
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
                        dropdownColor: AppColors.surfaceRaised,
                        borderRadius: BorderRadius.circular(14),
                        icon: const Icon(
                          Icons.keyboard_arrow_down_rounded,
                          color: AppColors.muted,
                          size: 20,
                        ),
                        style: const TextStyle(
                          color: AppColors.text,
                          fontSize: 13.5,
                          fontWeight: FontWeight.w600,
                        ),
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
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.green,
                foregroundColor: const Color(0xFF03251A),
                minimumSize: const Size.fromHeight(48),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              icon: const Icon(Icons.add_rounded, size: 19),
              label: const Text('Add Course'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCoursesCard() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Text(
              'Courses (${_courses.length})',
              style: const TextStyle(
                color: AppColors.text,
                fontSize: 15.5,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(width: 8),
            if (_courses.isNotEmpty)
              const Expanded(
                child: Align(
                  alignment: Alignment.centerRight,
                  child: Text(
                    'GPA updates automatically',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: AppColors.muted,
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 10),
        if (_courses.isEmpty)
          Container(
            padding: const EdgeInsets.symmetric(vertical: 26, horizontal: 16),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppColors.border),
            ),
            child: const Column(
              children: [
                Icon(
                  Icons.menu_book_outlined,
                  size: 36,
                  color: AppColors.muted,
                ),
                SizedBox(height: 8),
                Text(
                  'No courses yet. Add your first course above.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: AppColors.muted,
                    fontSize: 12.5,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          )
        else
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var index = 0; index < _courses.length; index++)
                _CourseRow(
                  index: index,
                  course: _courses[index],
                  onRemove: () => _removeCourse(index),
                ),
            ],
          ),
      ],
    );
  }

  Widget _buildSummaryCard(GpaSummary summary, double? cgpa) {
    final classification = _courses.isEmpty
        ? 'Add courses to see your classification'
        : degreeClassification(summary.gpa);

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF10233D), Color(0xFF0C192C)],
        ),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(
            color: AppColors.green.withValues(alpha: 0.08),
            blurRadius: 26,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'Your GPA',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: AppColors.text,
              fontSize: 15,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 14),
          Center(
            child: SizedBox(
              width: 176,
              height: 176,
              child: CustomPaint(
                painter: _GpaRingPainter(
                  progress: (summary.gpa / 5).clamp(0, 1),
                ),
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        summary.gpa.toStringAsFixed(2),
                        key: const Key('gpaValue'),
                        style: const TextStyle(
                          color: AppColors.text,
                          fontSize: 40,
                          fontWeight: FontWeight.w800,
                          height: 1,
                          letterSpacing: -1,
                        ),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        '/ 5.00',
                        style: TextStyle(
                          color: AppColors.muted,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          if (_courses.isEmpty)
            Text(
              classification,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: AppColors.muted,
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
            )
          else
            Center(
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: AppColors.green.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(
                    color: AppColors.green.withValues(alpha: 0.35),
                  ),
                ),
                child: Text(
                  classification,
                  style: const TextStyle(
                    color: AppColors.green,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _StatTile(
                  icon: Icons.schedule_rounded,
                  label: 'Total Units',
                  value: '${summary.totalUnits}',
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _StatTile(
                  icon: Icons.star_border_rounded,
                  label: 'Quality Points',
                  value: '${summary.qualityPoints}',
                ),
              ),
              if (cgpa != null) ...[
                const SizedBox(width: 10),
                Expanded(
                  child: _StatTile(
                    icon: Icons.insights_rounded,
                    label: 'CGPA',
                    value: cgpa.toStringAsFixed(2),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildGradeScaleCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Grade Scale',
            style: TextStyle(
              color: AppColors.text,
              fontSize: 14,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final entry in gradePoints.entries)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceRaised,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: _gradeColor(entry.key).withValues(alpha: 0.35),
                    ),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        entry.key,
                        style: TextStyle(
                          color: _gradeColor(entry.key),
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${entry.value} pts',
                        style: const TextStyle(
                          color: AppColors.muted,
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
          const SizedBox(height: 10),
          const Text(
            '* Grade scale follows the Nigerian 5-point system.',
            style: TextStyle(
              color: AppColors.muted,
              fontSize: 10.5,
              fontStyle: FontStyle.italic,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPreviousCard() {
    return Material(
      color: AppColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: const BorderSide(color: AppColors.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          tilePadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
          childrenPadding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
          iconColor: AppColors.cyan,
          collapsedIconColor: AppColors.muted,
          title: const Text(
            'Include previous semester (optional)',
            style: TextStyle(
              color: AppColors.text,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
          subtitle: const Text(
            'Add your previous CGPA and units to compute CGPA',
            style: TextStyle(
              color: AppColors.muted,
              fontSize: 11,
              height: 1.35,
            ),
          ),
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
                    style: const TextStyle(
                      color: AppColors.text,
                      fontSize: 13.5,
                      fontWeight: FontWeight.w600,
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
                const SizedBox(width: 10),
                Expanded(
                  child: TextFormField(
                    key: const Key('previousUnitsField'),
                    controller: _previousUnitsController,
                    keyboardType: TextInputType.number,
                    style: const TextStyle(
                      color: AppColors.text,
                      fontSize: 13.5,
                      fontWeight: FontWeight.w600,
                    ),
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
      ),
    );
  }

  Widget _buildTipCard() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: const Row(
        children: [
          Icon(Icons.verified_user_outlined, size: 17, color: AppColors.teal),
          SizedBox(width: 9),
          Expanded(
            child: Text(
              'Tip: Enter all your courses and credit hours accurately for the best result.',
              style: TextStyle(
                color: AppColors.muted,
                fontSize: 11.5,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAboutCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: AppColors.amber.withValues(alpha: 0.14),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.lightbulb_outline_rounded,
                  size: 18,
                  color: AppColors.amber,
                ),
              ),
              const SizedBox(width: 10),
              const Text(
                'About CGPA',
                style: TextStyle(
                  color: AppColors.text,
                  fontSize: 13.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          const Text(
            'CGPA (Cumulative Grade Point Average) is a measure of your overall '
            'academic performance across semesters.',
            style: TextStyle(
              color: AppColors.muted,
              fontSize: 11.8,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildResetButton() {
    return OutlinedButton.icon(
      key: const Key('resetCgpaButton'),
      onPressed: _resetAll,
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.muted,
        side: const BorderSide(color: AppColors.border),
        minimumSize: const Size.fromHeight(46),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        textStyle: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
      ),
      icon: const Icon(Icons.refresh_rounded, size: 18),
      label: const Text('Reset'),
    );
  }
}

class _CourseRow extends StatelessWidget {
  const _CourseRow({
    required this.index,
    required this.course,
    required this.onRemove,
  });

  final int index;
  final CourseResult course;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final color = _gradeColor(course.grade);
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Container(
            width: 26,
            height: 26,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: AppColors.surfaceRaised,
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.border),
            ),
            child: Text(
              '${index + 1}',
              style: const TextStyle(
                color: AppColors.muted,
                fontSize: 11,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  course.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppColors.text,
                    fontSize: 13.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${course.units} units • ${course.gradePoint} pts/unit • '
                  '${course.qualityPoints} quality points',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppColors.muted,
                    fontSize: 10.8,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: color.withValues(alpha: 0.4)),
            ),
            child: Text(
              course.grade,
              style: TextStyle(
                color: color,
                fontSize: 11.5,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          IconButton(
            key: ValueKey('removeCourse_$index'),
            tooltip: 'Remove course',
            onPressed: onRemove,
            icon: const Icon(
              Icons.delete_outline_rounded,
              size: 19,
              color: AppColors.coral,
            ),
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(minWidth: 34, minHeight: 34),
            visualDensity: VisualDensity.compact,
          ),
        ],
      ),
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.surfaceRaised.withValues(alpha: 0.85),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 13, color: AppColors.cyan),
              const SizedBox(width: 5),
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppColors.muted,
                    fontSize: 10.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              value,
              style: const TextStyle(
                color: AppColors.text,
                fontSize: 18,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _GpaRingPainter extends CustomPainter {
  const _GpaRingPainter({required this.progress});

  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.shortestSide - 14) / 2;
    final rect = Rect.fromCircle(center: center, radius: radius);

    final track = Paint()
      ..color = AppColors.border
      ..style = PaintingStyle.stroke
      ..strokeWidth = 10;
    canvas.drawCircle(center, radius, track);

    if (progress <= 0) return;

    final glow = Paint()
      ..color = AppColors.green.withValues(alpha: 0.22)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 18
      ..strokeCap = StrokeCap.round;
    final arcRect = Rect.fromCircle(center: center, radius: radius);
    canvas.drawArc(arcRect, -math.pi / 2, 2 * math.pi * progress, false, glow);

    final arc = Paint()
      ..shader = const SweepGradient(
        colors: [Color(0xFF3FE08A), Color(0xFF2BC7B4)],
      ).createShader(rect)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 10
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(arcRect, -math.pi / 2, 2 * math.pi * progress, false, arc);
  }

  @override
  bool shouldRepaint(covariant _GpaRingPainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}
