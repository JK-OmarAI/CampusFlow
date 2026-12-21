import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/l10n/app_localizations.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/date_time_utils.dart';
import '../../core/widgets/campus_emblem.dart';
import '../../core/widgets/sample_badge.dart';
import '../../core/widgets/section_header.dart';
import '../../models/course.dart';
import '../../providers/auth_provider.dart';
import '../../providers/courses_provider.dart';
import '../../providers/dashboard_stats_provider.dart';
import '../../providers/tasks_provider.dart';
import '../../routing/app_router.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authProvider).currentUser;
    final stats = ref.watch(dashboardStatsProvider);
    final courses = ref.watch(coursesProvider);

    final l10n = context.l10n;

    final now = DateTime.now();

    final courseById = <String, Course>{for (final c in courses) c.id: c};
    final firstName =
        (user?.name.trim().isNotEmpty == true
                ? user!.name.trim()
                : l10n.studentFallbackName)
            .split(' ')
            .first;

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            const CampusEmblem(size: 32),
            const SizedBox(width: 10),
            Flexible(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(l10n.appName),
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: l10n.analytics,
            icon: const Icon(Icons.insights_rounded),
            onPressed: () => context.push(AppRoutes.analytics),
          ),
          IconButton(
            tooltip: l10n.profileAndSettings,
            icon: const Icon(Icons.person_outline_rounded),
            onPressed: () => context.push(AppRoutes.profile),
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
          children: [
            // Hero Greeting & Progress Banner
            _progressBanner(context, stats, firstName, now),

            const SizedBox(height: 16),

            // KPI Metrics Grid
            ..._metrics(context, stats),

            const SizedBox(height: 22),

            // Quick Actions (Horizontal scroll)
            SectionHeader(title: l10n.quickAccess),
            const SizedBox(height: 8),
            _quickActions(context),

            const SizedBox(height: 22),

            // Today's Schedule
            ..._todaySchedule(context, stats, now, courseById),

            const SizedBox(height: 20),

            // Upcoming Deadlines
            ..._deadlines(context, stats, now, courseById, ref),
          ],
        ),
      ),
    );
  }

  Widget _progressBanner(
    BuildContext context,
    DashboardStats stats,
    String firstName,
    DateTime now,
  ) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final isAr = l10n.isArabic;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        gradient: const LinearGradient(
          begin: AlignmentDirectional.topStart,
          end: AlignmentDirectional.bottomEnd,
          colors: [AppColors.indigo, AppColors.violet],
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.indigo.withValues(alpha: 0.28),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '${DateTimeUtils.greetingForHour(now.hour, isArabic: isAr)}, $firstName',
            style: theme.textTheme.headlineSmall?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.4,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '${DateTimeUtils.weekdayName(now.weekday, isArabic: isAr)} • ${DateTimeUtils.formatDate(now, isArabic: isAr)}',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: Colors.white.withValues(alpha: 0.85),
            ),
          ),
          const SizedBox(height: 14),
          // Subtle real-data motivation / momentum strip
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                Icon(
                  stats.overdueTaskCount > 0
                      ? Icons.priority_high_rounded
                      : Icons.local_fire_department_rounded,
                  size: 18,
                  color: stats.overdueTaskCount > 0
                      ? AppColors.amber
                      : AppColors.emerald,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    l10n.motivationBanner(
                      completedCount: stats.completedTasksCount,
                      weeklyMinutes: stats.weeklyStudyMinutes,
                      overdueCount: stats.overdueTaskCount,
                    ),
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            spacing: 6,
            runSpacing: 4,
            children: [
              Text(
                l10n.weeklyTaskProgress,
                style: theme.textTheme.labelLarge?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                '${stats.weeklyCompletedCount}/${stats.weeklyTotalCount} (${(stats.weeklyCompletionRate * 100).round()}%)',
                style: theme.textTheme.labelLarge?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: TweenAnimationBuilder<double>(
              tween: Tween<double>(begin: 0, end: stats.weeklyCompletionRate),
              duration: const Duration(milliseconds: 450),
              curve: Curves.easeOutCubic,
              builder: (context, value, _) => LinearProgressIndicator(
                value: value,
                minHeight: 8,
                backgroundColor: Colors.white.withValues(alpha: 0.25),
                valueColor: const AlwaysStoppedAnimation<Color>(
                  AppColors.emerald,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _metrics(BuildContext context, DashboardStats stats) {
    final l10n = context.l10n;
    return [
      Row(
        children: [
          Expanded(
            child: _MetricCard(
              key: const Key('course_count'),
              icon: Icons.school_rounded,
              accent: AppColors.indigo,
              label: l10n.navCourses,
              value: '${stats.courseCount}',
              subtitle: l10n.creditsCount(
                stats.totalCredits.toStringAsFixed(1),
              ),
              onTap: () => context.go(AppRoutes.courses),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _MetricCard(
              icon: Icons.grade_rounded,
              accent: AppColors.emerald,
              label: l10n.currentGpa,
              value: stats.gpa.toStringAsFixed(2),
              subtitle: l10n.referenceScale4,
              onTap: () => context.push(AppRoutes.gpa),
            ),
          ),
        ],
      ),
      const SizedBox(height: 12),
      Row(
        children: [
          Expanded(
            child: _MetricCard(
              icon: Icons.timer_rounded,
              accent: AppColors.violet,
              label: l10n.studyTime,
              value: l10n.minutesShort(stats.totalStudyMinutes),
              subtitle: l10n.minutesThisWeek(stats.weeklyStudyMinutes),
              onTap: () => context.push(AppRoutes.focus),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _MetricCard(
              icon: Icons.warning_amber_rounded,
              accent: stats.overdueTaskCount > 0
                  ? AppColors.rose
                  : AppColors.emerald,
              highlightBorder: stats.overdueTaskCount > 0,
              label: l10n.overdue,
              value: '${stats.overdueTaskCount}',
              subtitle: l10n.doneRatio(
                stats.completedTasksCount,
                stats.totalTasksCount,
              ),
              onTap: () => context.go(AppRoutes.tasks),
            ),
          ),
        ],
      ),
    ];
  }

  Widget _quickActions(BuildContext context) {
    final l10n = context.l10n;
    return SizedBox(
      height: 94,
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: [
          _QuickActionTile(
            key: const Key('quick_gpa'),
            icon: Icons.calculate_rounded,
            label: l10n.gpaCalcShort,
            color: AppColors.emerald,
            onTap: () => context.push(AppRoutes.gpa),
          ),
          _QuickActionTile(
            icon: Icons.hourglass_bottom_rounded,
            label: l10n.focusTimer,
            color: AppColors.indigo,
            onTap: () => context.push(AppRoutes.focus),
          ),
          _QuickActionTile(
            icon: Icons.local_library_rounded,
            label: l10n.library,
            color: AppColors.sky,
            onTap: () => context.push(AppRoutes.library),
          ),
          _QuickActionTile(
            icon: Icons.bar_chart_rounded,
            label: l10n.analytics,
            color: AppColors.violet,
            onTap: () => context.push(AppRoutes.analytics),
          ),
          _QuickActionTile(
            icon: Icons.settings_rounded,
            label: l10n.settings,
            color: AppColors.amber,
            onTap: () => context.push(AppRoutes.profile),
          ),
        ],
      ),
    );
  }

  List<Widget> _todaySchedule(
    BuildContext context,
    DashboardStats stats,
    DateTime now,
    Map<String, Course> courseById,
  ) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final isAr = l10n.isArabic;
    return [
      SectionHeader(
        title: l10n.todaysSchedule,
        actionLabel: l10n.fullWeek,
        onAction: () => context.go(AppRoutes.schedule),
      ),
      const SizedBox(height: 8),
      if (stats.todaySchedule.isEmpty)
        Card(
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Row(
              children: [
                Icon(
                  Icons.event_available_rounded,
                  color: theme.colorScheme.primary,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    l10n.noClassesScheduled(
                      DateTimeUtils.weekdayName(now.weekday, isArabic: isAr),
                    ),
                    style: theme.textTheme.bodyMedium,
                  ),
                ),
              ],
            ),
          ),
        )
      else
        ...stats.todaySchedule.map((entry) {
          final course = courseById[entry.courseId];
          final color = Color(
            course?.colorValue ?? AppColors.indigo.toARGB32(),
          );
          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Card(
              child: ListTile(
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 6,
                ),
                leading: Container(
                  width: 6,
                  height: 44,
                  decoration: BoxDecoration(
                    color: color,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
                title: Row(
                  children: [
                    Expanded(
                      child: Text(
                        course?.name ?? l10n.courseLabel,
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                    if (entry.isSample) const SampleBadge(),
                  ],
                ),
                subtitle: Text(
                  '${DateTimeUtils.formatMinutes(entry.startMinutes, isArabic: isAr)} – ${DateTimeUtils.formatMinutes(entry.endMinutes, isArabic: isAr)} • ${entry.location}',
                ),
                onTap: () => context.go(AppRoutes.schedule),
              ),
            ),
          );
        }),
    ];
  }

  List<Widget> _deadlines(
    BuildContext context,
    DashboardStats stats,
    DateTime now,
    Map<String, Course> courseById,
    WidgetRef ref,
  ) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final isAr = l10n.isArabic;
    return [
      SectionHeader(
        title: l10n.upcomingDeadlines,
        actionLabel: l10n.allTasks,
        onAction: () => context.go(AppRoutes.tasks),
      ),
      const SizedBox(height: 8),
      if (stats.upcomingTasks.isEmpty)
        Card(
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Row(
              children: [
                const Icon(
                  Icons.check_circle_outline_rounded,
                  color: AppColors.emerald,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    l10n.allCaughtUp,
                    style: theme.textTheme.bodyMedium,
                  ),
                ),
              ],
            ),
          ),
        )
      else
        ...stats.upcomingTasks.map((task) {
          final course = task.courseId != null
              ? courseById[task.courseId]
              : null;
          final isOverdue = task.isOverdueAt(now);
          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Card(
              shape: isOverdue
                  ? RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18),
                      side: BorderSide(
                        color: AppColors.rose.withValues(alpha: 0.65),
                        width: 1.3,
                      ),
                    )
                  : null,
              child: ListTile(
                leading: Checkbox(
                  value: task.isCompleted,
                  onChanged: (_) async {
                    final ok = await ref
                        .read(tasksProvider.notifier)
                        .toggleComplete(task.id);
                    if (ok && context.mounted && !task.isCompleted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          duration: const Duration(seconds: 2),
                          content: Text(l10n.taskCompletedToast),
                        ),
                      );
                    }
                  },
                ),
                title: Row(
                  children: [
                    Expanded(
                      child: Text(
                        task.title,
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                    ),
                    if (task.isSample) const SampleBadge(),
                  ],
                ),
                subtitle: Text(
                  '${course?.code.isNotEmpty == true ? course!.code : (course?.name ?? l10n.general)} • ${isOverdue ? l10n.overdueShort(DateTimeUtils.formatShortDate(task.dueDate, isArabic: isAr)) : l10n.dueShort(DateTimeUtils.formatShortDate(task.dueDate, isArabic: isAr))}',
                  style: TextStyle(
                    color: isOverdue
                        ? AppColors.rose
                        : theme.colorScheme.onSurfaceVariant,
                    fontWeight: isOverdue ? FontWeight.w600 : FontWeight.normal,
                  ),
                ),
                onTap: () => context.go(AppRoutes.tasks),
              ),
            ),
          );
        }),
    ];
  }
}

class _MetricCard extends StatelessWidget {
  final IconData icon;
  final Color accent;
  final String label;
  final String value;
  final String subtitle;
  final VoidCallback onTap;
  final bool highlightBorder;

  const _MetricCard({
    super.key,
    required this.icon,
    required this.accent,
    required this.label,
    required this.value,
    required this.subtitle,
    required this.onTap,
    this.highlightBorder = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      shape: highlightBorder
          ? RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18),
              side: BorderSide(
                color: accent.withValues(alpha: 0.6),
                width: 1.3,
              ),
            )
          : null,
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: accent.withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(icon, size: 18, color: accent),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                value,
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _QuickActionTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _QuickActionTile({
    super.key,
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsetsDirectional.only(end: 12),
      child: SizedBox(
        width: 98,
        child: Card(
          child: InkWell(
            borderRadius: BorderRadius.circular(18),
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: color.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(icon, color: color, size: 22),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.labelMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
