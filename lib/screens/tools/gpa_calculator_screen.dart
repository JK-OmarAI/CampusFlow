import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/l10n/app_localizations.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/gpa_scale.dart';
import '../../core/utils/validators.dart';
import '../../core/widgets/empty_state.dart';
import '../../providers/courses_provider.dart';

class _GpaRow {
  final TextEditingController labelController;
  final TextEditingController creditsController;
  String? gradeLetter;

  _GpaRow({required String label, required double credits, this.gradeLetter})
    : labelController = TextEditingController(text: label),
      creditsController = TextEditingController(text: credits.toString());

  void dispose() {
    labelController.dispose();
    creditsController.dispose();
  }
}

class GpaCalculatorScreen extends ConsumerStatefulWidget {
  const GpaCalculatorScreen({super.key});

  @override
  ConsumerState<GpaCalculatorScreen> createState() =>
      _GpaCalculatorScreenState();
}

class _GpaCalculatorScreenState extends ConsumerState<GpaCalculatorScreen> {
  final _formKey = GlobalKey<FormState>();
  final List<_GpaRow> _rows = [];
  bool _initialized = false;

  @override
  void dispose() {
    for (final row in _rows) {
      row.dispose();
    }
    super.dispose();
  }

  /// Syncs rows directly from enrolled courses WITHOUT assuming fictional
  /// grades for ungraded courses or fabricating rows when no courses exist.
  void _syncFromCourses({bool notify = true}) {
    for (final row in _rows) {
      row.dispose();
    }
    _rows.clear();

    final courses = ref.read(coursesProvider);
    for (final c in courses) {
      _rows.add(
        _GpaRow(
          label: c.name,
          credits: c.creditHours,
          gradeLetter: c.gradeLetter, // null if ungraded — never assumed!
        ),
      );
    }
    if (notify) setState(() {});
  }

  double _computeGpa() {
    final entries = <GpaEntry>[];
    for (final row in _rows) {
      final grade = row.gradeLetter;
      final credits = double.tryParse(row.creditsController.text.trim());
      if (grade != null && credits != null && credits > 0) {
        entries.add(
          GpaEntry(
            label: row.labelController.text.trim(),
            creditHours: credits,
            gradeLetter: grade,
          ),
        );
      }
    }
    return GpaScale.calculateWeightedGpa(entries);
  }

  double _computeGradedCredits() {
    double sum = 0;
    for (final row in _rows) {
      final credits = double.tryParse(row.creditsController.text.trim());
      if (row.gradeLetter != null && credits != null && credits > 0) {
        sum += credits;
      }
    }
    return sum;
  }

  @override
  Widget build(BuildContext context) {
    if (!_initialized) {
      _initialized = true;
      _syncFromCourses(notify: false);
    }

    final gpa = _computeGpa();
    final gradedCredits = _computeGradedCredits();

    final l10n = context.l10n;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.gpaCalculator),
        actions: [
          TextButton.icon(
            onPressed: _syncFromCourses,
            icon: const Icon(Icons.refresh_rounded, size: 18),
            label: Text(l10n.syncCourses),
          ),
        ],
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
            children: [
              // Result Banner
              _resultBanner(context, gpa, gradedCredits),

              const SizedBox(height: 16),

              if (_rows.isEmpty)
                EmptyState(
                  icon: Icons.calculate_outlined,
                  title: l10n.noGpaRowsTitle,
                  message: l10n.noGpaRowsMessage,
                  actionLabel: l10n.addCourseRow,
                  onAction: () {
                    setState(() {
                      _rows.add(
                        _GpaRow(
                          label: '${l10n.courseLabel} 1',
                          credits: 3.0,
                          gradeLetter: null,
                        ),
                      );
                    });
                  },
                )
              else ...[
                ...List.generate(_rows.length, (index) {
                  return _gradeRow(context, index);
                }),
                const SizedBox(height: 4),
                OutlinedButton.icon(
                  key: const Key('gpa_add_row_button'),
                  onPressed: () {
                    setState(() {
                      _rows.add(
                        _GpaRow(
                          label: '${l10n.courseLabel} ${_rows.length + 1}',
                          credits: 3.0,
                          gradeLetter: null,
                        ),
                      );
                    });
                  },
                  icon: const Icon(Icons.add_rounded),
                  label: Text(l10n.addCourseRow),
                ),
              ],

              const SizedBox(height: 22),

              // Documented Grading Scale
              _gradingScale(context),
            ],
          ),
        ),
      ),
    );
  }

  Widget _resultBanner(BuildContext context, double gpa, double gradedCredits) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        gradient: const LinearGradient(
          begin: AlignmentDirectional.topStart,
          end: AlignmentDirectional.bottomEnd,
          colors: [AppColors.indigo, AppColors.emerald],
        ),
      ),
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        spacing: 6,
        runSpacing: 4,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.creditWeightedGpa,
                style: theme.textTheme.labelLarge?.copyWith(
                  color: Colors.white.withValues(alpha: 0.9),
                ),
              ),
              const SizedBox(height: 6),
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 220),
                child: Text(
                  gpa.toStringAsFixed(2),
                  key: ValueKey('gpa_${gpa.toStringAsFixed(2)}'),
                  style: theme.textTheme.displaySmall?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                l10n.gradedCredits,
                style: theme.textTheme.labelMedium?.copyWith(
                  color: Colors.white.withValues(alpha: 0.85),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                gradedCredits.toStringAsFixed(1),
                key: const Key('gpa_graded_credits'),
                style: theme.textTheme.headlineSmall?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _gradeRow(BuildContext context, int index) {
    final l10n = context.l10n;
    final row = _rows[index];
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: row.labelController,
                      decoration: InputDecoration(
                        labelText: l10n.courseName,
                        isDense: true,
                      ),
                      validator: (v) => Validators.requiredText(
                        v,
                        fieldName: l10n.courseName,
                        l10n: l10n,
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: l10n.delete,
                    icon: const Icon(Icons.delete_outline),
                    onPressed: () {
                      setState(() {
                        final removed = _rows.removeAt(index);
                        removed.dispose();
                      });
                    },
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: row.creditsController,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      decoration: InputDecoration(
                        labelText: l10n.creditsLabel,
                        isDense: true,
                      ),
                      validator: (v) => Validators.positiveNumber(
                        v,
                        fieldName: l10n.creditsLabel,
                        min: 0.5,
                        max: 12.0,
                        l10n: l10n,
                      ),
                      onChanged: (_) => setState(() {}),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: DropdownButtonFormField<String?>(
                      initialValue: row.gradeLetter,
                      isExpanded: true,
                      decoration: InputDecoration(
                        labelText: l10n.gradeLabel,
                        isDense: true,
                      ),
                      items: [
                        DropdownMenuItem<String?>(
                          value: null,
                          child: Text(l10n.selectGrade),
                        ),
                        ...GpaScale.grades.map(
                          (g) => DropdownMenuItem<String?>(
                            value: g,
                            child: Text(
                              '$g (${GpaScale.pointsFor(g)!.toStringAsFixed(1)})',
                            ),
                          ),
                        ),
                      ],
                      onChanged: (val) {
                        setState(() => row.gradeLetter = val);
                      },
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _gradingScale(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.gpaScaleTitle,
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              l10n.gpaScaleDesc,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: GpaScale.gradePoints.entries
                  .map(
                    (e) => Chip(
                      label: Text(
                        '${e.key} = ${e.value.toStringAsFixed(1)}',
                        style: const TextStyle(fontSize: 12),
                      ),
                    ),
                  )
                  .toList(),
            ),
          ],
        ),
      ),
    );
  }
}
