import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/utils/gpa_scale.dart';
import '../models/focus_session.dart';
import '../models/schedule_entry.dart';
import '../models/task_item.dart';
import 'courses_provider.dart';
import 'focus_provider.dart';
import 'schedule_provider.dart';
import 'tasks_provider.dart';

class DashboardStats {
  final int courseCount;
  final double gpa;
  final double totalCredits;
  final List<ScheduleEntry> todaySchedule;
  final List<TaskItem> upcomingTasks;
  final int overdueTaskCount;
  final int completedTasksCount;
  final int totalTasksCount;
  final int weeklyCompletedCount;
  final int weeklyTotalCount;
  final double weeklyCompletionRate;
  final double averageAttendancePercent;
  final int totalStudyMinutes;
  final int weeklyStudyMinutes;

  const DashboardStats({
    required this.courseCount,
    required this.gpa,
    required this.totalCredits,
    required this.todaySchedule,
    required this.upcomingTasks,
    required this.overdueTaskCount,
    required this.completedTasksCount,
    required this.totalTasksCount,
    required this.weeklyCompletedCount,
    required this.weeklyTotalCount,
    required this.weeklyCompletionRate,
    required this.averageAttendancePercent,
    required this.totalStudyMinutes,
    required this.weeklyStudyMinutes,
  });
}

/// Purely derived provider computing real statistics from live application state.
final dashboardStatsProvider = Provider<DashboardStats>((ref) {
  final courses = ref.watch(coursesProvider);
  final schedule = ref.watch(scheduleProvider);
  final tasks = ref.watch(tasksProvider);
  final focusState = ref.watch(focusProvider);

  final now = DateTime.now();
  final todayStart = DateTime(now.year, now.month, now.day);
  final weekStart = todayStart.subtract(Duration(days: now.weekday - 1));
  final weekEnd = weekStart.add(const Duration(days: 7));

  // Weighted GPA from courses that have a grade set
  final gpaEntries = courses
      .where((c) => c.gradeLetter != null && c.creditHours > 0)
      .map(
        (c) => GpaEntry(
          label: c.name,
          creditHours: c.creditHours,
          gradeLetter: c.gradeLetter!,
        ),
      )
      .toList();
  final gpa = GpaScale.calculateWeightedGpa(gpaEntries);
  final totalCredits = courses.fold<double>(0, (sum, c) => sum + c.creditHours);

  // Today's schedule (already chronologically sorted in scheduleProvider)
  final todaySchedule = schedule
      .where((e) => e.dayOfWeek == now.weekday)
      .toList();

  // Upcoming & overdue tasks
  final incompleteTasks = tasks.where((t) => !t.isCompleted).toList()
    ..sort((a, b) => a.dueDate.compareTo(b.dueDate));
  final overdueCount = tasks.where((t) => t.isOverdueAt(now)).length;
  final completedCount = tasks.where((t) => t.isCompleted).length;

  // Weekly task completion progress (tasks due this week or completed this week)
  final weeklyTasks = tasks.where((t) {
    final dueInWeek =
        !t.dueDate.isBefore(weekStart) && t.dueDate.isBefore(weekEnd);
    final completedInWeek =
        t.completedAt != null &&
        !t.completedAt!.isBefore(weekStart) &&
        t.completedAt!.isBefore(weekEnd);
    return dueInWeek || completedInWeek;
  }).toList();

  final weeklyCompleted = weeklyTasks.where((t) => t.isCompleted).length;
  final weeklyTotal = weeklyTasks.length;
  final weeklyRate = weeklyTotal == 0
      ? 0.0
      : (weeklyCompleted / weeklyTotal).clamp(0.0, 1.0);

  // Attendance average across courses that have recorded classes
  final trackedCourses = courses.where((c) => c.totalClasses > 0).toList();
  final avgAttendance = trackedCourses.isEmpty
      ? 0.0
      : trackedCourses.fold<double>(0, (sum, c) => sum + c.attendancePercent) /
            trackedCourses.length;

  // Study time from focus sessions (only study mode counts as study time)
  final studySessions = focusState.history
      .where((s) => s.mode == FocusMode.study)
      .toList();
  final totalStudyMinutes = studySessions.fold<int>(
    0,
    (sum, s) => sum + s.durationMinutes,
  );
  final weeklyStudyMinutes = studySessions
      .where((s) => !s.completedAt.isBefore(weekStart))
      .fold<int>(0, (sum, s) => sum + s.durationMinutes);

  return DashboardStats(
    courseCount: courses.length,
    gpa: gpa,
    totalCredits: totalCredits,
    todaySchedule: todaySchedule,
    upcomingTasks: incompleteTasks.take(5).toList(),
    overdueTaskCount: overdueCount,
    completedTasksCount: completedCount,
    totalTasksCount: tasks.length,
    weeklyCompletedCount: weeklyCompleted,
    weeklyTotalCount: weeklyTotal,
    weeklyCompletionRate: weeklyRate,
    averageAttendancePercent: avgAttendance,
    totalStudyMinutes: totalStudyMinutes,
    weeklyStudyMinutes: weeklyStudyMinutes,
  );
});
