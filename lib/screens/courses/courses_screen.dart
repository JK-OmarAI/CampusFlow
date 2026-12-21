import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/l10n/app_localizations.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/gpa_scale.dart';
import '../../core/utils/validators.dart';
import '../../core/widgets/confirm_dialog.dart';
import '../../core/widgets/empty_state.dart';
import '../../core/widgets/sample_badge.dart';
import '../../models/course.dart';
import '../../providers/courses_provider.dart';
import '../../routing/app_router.dart';

class CoursesScreen extends ConsumerWidget {
  const CoursesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final courses = ref.watch(coursesProvider);

    final l10n = context.l10n;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.coursesTitle),
        actions: [
          IconButton(
            tooltip: l10n.addCourse,
            icon: const Icon(Icons.add_rounded),
            onPressed: () => showCourseEditorSheet(context, ref),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'courses_screen',
        onPressed: () => showCourseEditorSheet(context, ref),
        icon: const Icon(Icons.add_rounded),
        label: Text(l10n.addCourse),
      ),
      body: SafeArea(
        child: courses.isEmpty
            ? EmptyState(
                icon: Icons.menu_book_rounded,
                title: l10n.noCoursesTitle,
                message: l10n.noCoursesMessage,
                actionLabel: l10n.addFirstCourse,
                onAction: () => showCourseEditorSheet(context, ref),
              )
            : ListView.separated(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
                itemCount: courses.length,
                separatorBuilder: (_, _) => const SizedBox(height: 12),
                itemBuilder: (context, index) {
                  final course = courses[index];
                  return _courseCard(context, ref, course);
                },
              ),
      ),
    );
  }

  Widget _courseCard(BuildContext context, WidgetRef ref, Course course) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final color = Color(course.colorValue);
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: () => context.push('${AppRoutes.courses}/${course.id}'),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 12,
                    height: 40,
                    decoration: BoxDecoration(
                      color: color,
                      borderRadius: BorderRadius.circular(6),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            if (course.code.isNotEmpty) ...[
                              Text(
                                course.code,
                                style: theme.textTheme.labelMedium?.copyWith(
                                  color: color,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(width: 8),
                            ],
                            if (course.isSample) const SampleBadge(),
                          ],
                        ),
                        Text(
                          course.name,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                  PopupMenuButton<String>(
                    onSelected: (value) async {
                      if (value == 'edit') {
                        showCourseEditorSheet(context, ref, existing: course);
                      } else if (value == 'delete') {
                        final confirmed = await showConfirmDialog(
                          context: context,
                          title: l10n.deleteCourseTitle,
                          message: l10n.deleteCourseMessage(course.name),
                        );
                        if (confirmed) {
                          await ref
                              .read(coursesProvider.notifier)
                              .deleteCourse(course.id);
                        }
                      }
                    },
                    itemBuilder: (context) => [
                      PopupMenuItem(value: 'edit', child: Text(l10n.edit)),
                      PopupMenuItem(value: 'delete', child: Text(l10n.delete)),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 6,
                children: [
                  _InfoChip(
                    key: const Key('instructor'),
                    icon: Icons.person_outline,
                    label: course.instructor.isEmpty
                        ? l10n.tba
                        : course.instructor,
                  ),
                  _InfoChip(
                    icon: Icons.location_on_outlined,
                    label: course.location.isEmpty
                        ? l10n.noRoom
                        : course.location,
                  ),
                  _InfoChip(
                    icon: Icons.stars_outlined,
                    label: l10n.crShort(course.creditHours.toStringAsFixed(1)),
                  ),
                  _InfoChip(
                    icon: Icons.grade_outlined,
                    label: l10n.gradeShort(course.gradeLetter ?? l10n.unset),
                  ),
                  _InfoChip(
                    icon: Icons.fact_check_outlined,
                    label: course.totalClasses == 0
                        ? l10n.attendanceNone
                        : l10n.attendanceShort(
                            course.attendancePercent.round(),
                            course.attendedClasses,
                            course.totalClasses,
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
}

class _InfoChip extends StatelessWidget {
  final IconData icon;
  final String label;

  const _InfoChip({super.key, required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest.withValues(
          alpha: 0.45,
        ),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: theme.colorScheme.onSurfaceVariant),
          const SizedBox(width: 5),
          Flexible(child: Text(label, style: theme.textTheme.bodySmall)),
        ],
      ),
    );
  }
}

Future<void> showCourseEditorSheet(
  BuildContext context,
  WidgetRef ref, {
  Course? existing,
}) async {
  final formKey = GlobalKey<FormState>();
  var nameInput = existing?.name ?? '';
  var codeInput = existing?.code ?? '';
  var instructorInput = existing?.instructor ?? '';
  var creditsInput = existing != null ? existing.creditHours.toString() : '3.0';
  var locationInput = existing?.location ?? '';
  var selectedColor = existing?.colorValue ?? AppColors.coursePalette.first;
  String? selectedGrade = existing?.gradeLetter;

  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (ctx) {
      final l10n = ctx.l10n;
      return StatefulBuilder(
        builder: (ctx, setSheetState) {
          final bottomInset = MediaQuery.viewInsetsOf(ctx).bottom;
          return SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(20, 20, 20, 24 + bottomInset),
            child: Form(
              key: formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    existing == null ? l10n.addCourse : l10n.editCourse,
                    style: Theme.of(ctx).textTheme.titleLarge
                        ?.copyWith(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    initialValue: nameInput,
                    onChanged: (value) => nameInput = value,
                    textCapitalization: TextCapitalization.words,
                    decoration: InputDecoration(
                      labelText: l10n.courseNameRequired,
                    ),
                    validator: (v) => Validators.requiredText(
                      v,
                      fieldName: l10n.courseName,
                      l10n: l10n,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          initialValue: codeInput,
                          onChanged: (value) => codeInput = value,
                          textCapitalization: TextCapitalization.characters,
                          decoration: InputDecoration(
                            labelText: l10n.courseCodeHint,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextFormField(
                          initialValue: creditsInput,
                          onChanged: (value) => creditsInput = value,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          decoration: InputDecoration(
                            labelText: l10n.creditHoursRequired,
                          ),
                          validator: (v) => Validators.positiveNumber(
                            v,
                            fieldName: l10n.creditHours,
                            min: 0.5,
                            max: 12.0,
                            l10n: l10n,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    initialValue: instructorInput,
                    onChanged: (value) => instructorInput = value,
                    textCapitalization: TextCapitalization.words,
                    decoration: InputDecoration(
                      labelText: l10n.instructorRequired,
                    ),
                    validator: (v) => Validators.requiredText(
                      v,
                      fieldName: l10n.instructor,
                      l10n: l10n,
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    initialValue: locationInput,
                    onChanged: (value) => locationInput = value,
                    decoration: InputDecoration(labelText: l10n.locationRoom),
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String?>(
                    initialValue: selectedGrade,
                    isExpanded: true,
                    decoration: InputDecoration(
                      labelText: l10n.currentGradeOptional,
                    ),
                    items: [
                      DropdownMenuItem<String?>(
                        value: null,
                        child: Text(l10n.notGradedYet),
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
                    onChanged: (val) =>
                        setSheetState(() => selectedGrade = val),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    l10n.accentColor,
                    style: Theme.of(ctx).textTheme.labelLarge,
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: AppColors.coursePalette.map((colorVal) {
                      final isSelected = selectedColor == colorVal;
                      return GestureDetector(
                        onTap: () =>
                            setSheetState(() => selectedColor = colorVal),
                        child: Container(
                          width: 34,
                          height: 34,
                          decoration: BoxDecoration(
                            color: Color(colorVal),
                            shape: BoxShape.circle,
                            border: isSelected
                                ? Border.all(
                                    color: Theme.of(ctx).colorScheme.onSurface,
                                    width: 3,
                                  )
                                : null,
                          ),
                          child: isSelected
                              ? const Icon(
                                  Icons.check,
                                  size: 18,
                                  color: Colors.white,
                                )
                              : null,
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 20),
                  FilledButton(
                    onPressed: () async {
                      if (!formKey.currentState!.validate()) return;
                      final credits = double.parse(creditsInput.trim());
                      final notifier = ref.read(coursesProvider.notifier);

                      if (existing == null) {
                        await notifier.addCourse(
                          name: nameInput,
                          code: codeInput,
                          instructor: instructorInput,
                          creditHours: credits,
                          colorValue: selectedColor,
                          location: locationInput,
                          gradeLetter: selectedGrade,
                        );
                      } else {
                        await notifier.updateCourse(
                          existing.copyWith(
                            name: nameInput.trim(),
                            code: codeInput.trim(),
                            instructor: instructorInput.trim(),
                            creditHours: credits,
                            colorValue: selectedColor,
                            location: locationInput.trim(),
                            gradeLetter: selectedGrade,
                            clearGrade: selectedGrade == null,
                          ),
                        );
                      }

                      if (ctx.mounted) Navigator.of(ctx).pop();
                    },
                    child: Text(
                      existing == null ? l10n.saveCourse : l10n.updateCourse,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      );
    },
  );
}
