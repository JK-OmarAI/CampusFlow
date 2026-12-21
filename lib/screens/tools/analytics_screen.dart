import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/l10n/app_localizations.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/gpa_scale.dart';
import '../../core/widgets/section_header.dart';
import '../../models/focus_session.dart';
import '../../providers/courses_provider.dart';
import '../../providers/dashboard_stats_provider.dart';
import '../../providers/focus_provider.dart';

class AnalyticsScreen extends ConsumerWidget {
  const AnalyticsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stats = ref.watch(dashboardStatsProvider);
    final courses = ref.watch(coursesProvider);
    final sessions = ref.watch(focusProvider).history;
    final theme = Theme.of(context);
    final l10n = context.l10n;

    final overallCompletionRate = stats.totalTasksCount == 0
        ? 0.0
        : (stats.completedTasksCount / stats.totalTasksCount).clamp(0.0, 1.0);

    final studyByCourse = <String, int>{};
    for (final s in sessions.where((s) => s.mode == FocusMode.study)) {
      final key = s.courseId ?? '__general__';
      studyByCourse[key] = (studyByCourse[key] ?? 0) + s.durationMinutes;
    }

    return Scaffold(
      appBar: AppBar(title: Text(l10n.academicAnalytics)),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
          children: [
            ..._summary(context, stats, overallCompletionRate),

            const SizedBox(height: 22),

            SectionHeader(title: l10n.taskCompletionProgress),
            const SizedBox(height: 8),
            _completion(context, stats, overallCompletionRate),

            const SizedBox(height: 22),

            SectionHeader(title: l10n.coursePerfAttendance),
            const SizedBox(height: 8),
            if (courses.isEmpty)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Text(l10n.addCoursesForCharts),
                ),
              )
            else
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: courses.map((course) {
                      final color = Color(course.colorValue);
                      final gradePts = GpaScale.pointsFor(course.gradeLetter);
                      final studyMins = studyByCourse[course.id] ?? 0;

                      return Padding(
                        padding: const EdgeInsets.only(bottom: 16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Text(
                                    course.code.isEmpty
                                        ? course.name
                                        : '${course.code} — ${course.name}',
                                    style: theme.textTheme.titleSmall?.copyWith(
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                                Text(
                                  course.gradeLetter != null
                                      ? '${course.gradeLetter} (${gradePts?.toStringAsFixed(1)})'
                                      : l10n.ungraded,
                                  style: TextStyle(
                                    color: color,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            _LabeledProgressBar(
                              key: ValueKey(course.id),
                              label: l10n.attendanceLabel,
                              trailing: course.totalClasses == 0
                                  ? l10n.noLogs
                                  : l10n.attendanceShort(
                                      course.attendancePercent.round(),
                                      course.attendedClasses,
                                      course.totalClasses,
                                    ),
                              value: course.totalClasses == 0
                                  ? 0
                                  : course.attendancePercent / 100.0,
                              color: color,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              l10n.loggedFocusTime(studyMins),
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  List<Widget> _summary(
    BuildContext context,
    DashboardStats stats,
    double overallCompletionRate,
  ) {
    final l10n = context.l10n;
    return [
      Row(
        children: [
          Expanded(
            child: _StatBox(
              key: const Key('task_completion'),
              label: l10n.taskCompletion,
              value: '${(overallCompletionRate * 100).round()}%',
              detail: l10n.doneRatio(
                stats.completedTasksCount,
                stats.totalTasksCount,
              ),
              color: AppColors.emerald,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _StatBox(
              label: l10n.avgAttendance,
              value: '${stats.averageAttendancePercent.round()}%',
              detail: '${stats.courseCount} ${l10n.navCourses}',
              color: AppColors.indigo,
            ),
          ),
        ],
      ),
      const SizedBox(height: 12),
      Row(
        children: [
          Expanded(
            child: _StatBox(
              label: l10n.studyTime,
              value: l10n.minSuffix(stats.totalStudyMinutes),
              detail: l10n.minutesThisWeek(stats.weeklyStudyMinutes),
              color: AppColors.violet,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _StatBox(
              label: l10n.weightedGpa,
              value: stats.gpa.toStringAsFixed(2),
              detail: l10n.creditsCount(stats.totalCredits.toStringAsFixed(1)),
              color: AppColors.sky,
            ),
          ),
        ],
      ),
    ];
  }

  Widget _completion(
    BuildContext context,
    DashboardStats stats,
    double overallCompletionRate,
  ) {
    final l10n = context.l10n;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _LabeledProgressBar(
              label: l10n.overallTasks,
              trailing: l10n.ofCount(
                stats.completedTasksCount,
                stats.totalTasksCount,
              ),
              value: overallCompletionRate,
              color: AppColors.emerald,
            ),
            const SizedBox(height: 14),
            _LabeledProgressBar(
              label: l10n.thisWeek,
              trailing: l10n.ofCount(
                stats.weeklyCompletedCount,
                stats.weeklyTotalCount,
              ),
              value: stats.weeklyCompletionRate,
              color: AppColors.indigo,
            ),
            if (stats.overdueTaskCount > 0) ...[
              const SizedBox(height: 12),
              Text(
                l10n.overdueAttention(stats.overdueTaskCount),
                style: const TextStyle(
                  color: AppColors.rose,
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _StatBox extends StatelessWidget {
  final String label;
  final String value;
  final String detail;
  final Color color;

  const _StatBox({
    super.key,
    required this.label,
    required this.value,
    required this.detail,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: theme.textTheme.labelMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              value,
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w800,
                color: color,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              detail,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LabeledProgressBar extends StatelessWidget {
  final String label;
  final String trailing;
  final double value;
  final Color color;

  const _LabeledProgressBar({
    super.key,
    required this.label,
    required this.trailing,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          spacing: 6,
          runSpacing: 4,
          children: [
            Text(label, style: theme.textTheme.bodySmall),
            Text(
              trailing,
              style: theme.textTheme.bodySmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: LinearProgressIndicator(
            value: value.clamp(0.0, 1.0),
            minHeight: 8,
            color: color,
            backgroundColor: color.withValues(alpha: 0.16),
          ),
        ),
      ],
    );
  }
}
