import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/l10n/app_localizations.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/date_time_utils.dart';
import '../../core/utils/gpa_scale.dart';
import '../../core/widgets/confirm_dialog.dart';
import '../../core/widgets/sample_badge.dart';
import '../../core/widgets/section_header.dart';
import '../../models/course.dart';
import '../../providers/courses_provider.dart';
import '../../providers/schedule_provider.dart';
import '../../providers/tasks_provider.dart';
import 'courses_screen.dart';

class CourseDetailScreen extends ConsumerWidget {
  final String courseId;

  const CourseDetailScreen({super.key, required this.courseId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final isAr = l10n.isArabic;
    final courses = ref.watch(coursesProvider);
    Course? course;
    for (final c in courses) {
      if (c.id == courseId) {
        course = c;
        break;
      }
    }

    if (course == null) {
      return Scaffold(
        appBar: AppBar(title: Text(l10n.courseDetails)),
        body: Center(child: Text(l10n.courseNotFound)),
      );
    }

    final currentCourse = course;
    final color = Color(currentCourse.colorValue);

    final schedule = ref
        .watch(scheduleProvider)
        .where((e) => e.courseId == currentCourse.id)
        .toList();
    final tasks = ref
        .watch(tasksProvider)
        .where((t) => t.courseId == currentCourse.id)
        .toList();

    return Scaffold(
      appBar: AppBar(
        title: Text(
          currentCourse.code.isEmpty ? currentCourse.name : currentCourse.code,
        ),
        actions: [
          IconButton(
            tooltip: l10n.editCourse,
            icon: const Icon(Icons.edit_outlined),
            onPressed: () =>
                showCourseEditorSheet(context, ref, existing: currentCourse),
          ),
          IconButton(
            tooltip: l10n.delete,
            icon: const Icon(Icons.delete_outline),
            onPressed: () async {
              final confirmed = await showConfirmDialog(
                context: context,
                title: l10n.deleteCourseTitle,
                message: l10n.deleteCourseMessage(currentCourse.name),
              );
              if (confirmed) {
                await ref
                    .read(coursesProvider.notifier)
                    .deleteCourse(currentCourse.id);
                if (context.mounted) context.pop();
              }
            },
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
          children: [
            _courseHeader(context, currentCourse, color),

            const SizedBox(height: 16),

            // Grade & Attendance Card
            _attendanceCard(context, currentCourse, ref),

            const SizedBox(height: 18),

            SectionHeader(title: l10n.classSchedule),
            const SizedBox(height: 8),
            if (schedule.isEmpty)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text(l10n.noScheduleLinked),
                ),
              )
            else
              ...schedule.map(
                (entry) => Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Card(
                    child: ListTile(
                      leading: Icon(Icons.schedule_rounded, color: color),
                      title: Text(
                        DateTimeUtils.weekdayName(
                          entry.dayOfWeek,
                          isArabic: isAr,
                        ),
                      ),
                      subtitle: Text(
                        '${DateTimeUtils.formatMinutes(entry.startMinutes, isArabic: isAr)} – ${DateTimeUtils.formatMinutes(entry.endMinutes, isArabic: isAr)} • ${entry.location}',
                      ),
                    ),
                  ),
                ),
              ),

            const SizedBox(height: 18),
            SectionHeader(title: l10n.assignmentsAndTasks),
            const SizedBox(height: 8),
            if (tasks.isEmpty)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text(l10n.noTasksLinked),
                ),
              )
            else
              ...tasks.map(
                (task) => Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Card(
                    child: CheckboxListTile(
                      value: task.isCompleted,
                      onChanged: (_) => ref
                          .read(tasksProvider.notifier)
                          .toggleComplete(task.id),
                      title: Text(
                        task.title,
                        style: TextStyle(
                          decoration: task.isCompleted
                              ? TextDecoration.lineThrough
                              : null,
                        ),
                      ),
                      subtitle: Text(
                        '${l10n.dueShort(DateTimeUtils.formatDate(task.dueDate, isArabic: isAr))} • ${l10n.priorityBadge(task.priority.name)}',
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _courseHeader(
    BuildContext context,
    Course currentCourse,
    Color color,
  ) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: LinearGradient(
          begin: AlignmentDirectional.topStart,
          end: AlignmentDirectional.bottomEnd,
          colors: [color, color.withValues(alpha: 0.72)],
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  currentCourse.name,
                  style: theme.textTheme.headlineSmall?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              if (currentCourse.isSample) const SampleBadge(),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            '${l10n.instructor}: ${currentCourse.instructor}',
            style: const TextStyle(color: Colors.white),
          ),
          const SizedBox(height: 4),
          Text(
            '${currentCourse.location.isEmpty ? l10n.tba : currentCourse.location} • ${l10n.creditsCount(currentCourse.creditHours.toStringAsFixed(1))}',
            style: TextStyle(color: Colors.white.withValues(alpha: 0.9)),
          ),
        ],
      ),
    );
  }

  Widget _attendanceCard(
    BuildContext context,
    Course currentCourse,
    WidgetRef ref,
  ) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.gradeAndAttendance,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String?>(
              initialValue: currentCourse.gradeLetter,
              isExpanded: true,
              decoration: InputDecoration(labelText: l10n.courseGradeScale),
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
              onChanged: (val) {
                ref
                    .read(coursesProvider.notifier)
                    .updateGrade(currentCourse.id, val);
              },
            ),
            const SizedBox(height: 16),
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              runSpacing: 4,
              children: [
                Text(
                  l10n.attendanceClasses(
                    currentCourse.attendedClasses,
                    currentCourse.totalClasses,
                  ),
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  currentCourse.totalClasses == 0
                      ? '--'
                      : '${currentCourse.attendancePercent.round()}%',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                    color:
                        currentCourse.attendancePercent >= 75 ||
                            currentCourse.totalClasses == 0
                        ? AppColors.emerald
                        : AppColors.rose,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: currentCourse.totalClasses == 0
                    ? 0
                    : currentCourse.attendancePercent / 100.0,
                minHeight: 8,
                color: currentCourse.attendancePercent >= 75
                    ? AppColors.emerald
                    : AppColors.amber,
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                FilledButton.icon(
                  onPressed: () {
                    ref
                        .read(coursesProvider.notifier)
                        .recordAttendance(currentCourse.id, attended: true);
                  },
                  icon: const Icon(Icons.check_rounded, size: 18),
                  label: Text(l10n.markPresent),
                ),
                OutlinedButton.icon(
                  onPressed: () {
                    ref
                        .read(coursesProvider.notifier)
                        .recordAttendance(currentCourse.id, attended: false);
                  },
                  icon: const Icon(Icons.close_rounded, size: 18),
                  label: Text(l10n.markAbsent),
                ),
                TextButton(
                  onPressed: currentCourse.totalClasses == 0
                      ? null
                      : () async {
                          final ok = await showConfirmDialog(
                            context: context,
                            title: l10n.resetAttendanceTitle,
                            message: l10n.resetAttendanceMessage(
                              currentCourse.name,
                            ),
                            confirmLabel: l10n.reset,
                          );
                          if (ok) {
                            await ref
                                .read(coursesProvider.notifier)
                                .resetAttendance(currentCourse.id);
                          }
                        },
                  child: Text(l10n.reset),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
