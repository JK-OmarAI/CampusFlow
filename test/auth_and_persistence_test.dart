import 'package:campusflow/models/task_item.dart';
import 'package:campusflow/providers/auth_provider.dart';
import 'package:campusflow/providers/courses_provider.dart';
import 'package:campusflow/providers/dashboard_stats_provider.dart';
import 'package:campusflow/providers/focus_provider.dart';
import 'package:campusflow/providers/storage_provider.dart';
import 'package:campusflow/providers/tasks_provider.dart';
import 'package:campusflow/providers/theme_provider.dart';
import 'package:campusflow/services/storage_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  late SharedPreferences prefs;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
  });

  group('Authentication & hashed password persistence', () {
    test(
      'registers user without storing plaintext password and persists login',
      () async {
        final container1 = ProviderContainer(
          overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
        );
        addTearDown(container1.dispose);

        const secret = 'SuperSecret99!';
        final err = await container1
            .read(authProvider.notifier)
            .register(
              name: 'Samira Lee',
              email: 'samira@uni.edu',
              password: secret,
            );
        expect(err, isNull);
        expect(container1.read(authProvider).isAuthenticated, isTrue);

        final rawUsers = prefs.getString(StorageService.keyUsers) ?? '';
        expect(rawUsers.contains(secret), isFalse);

        final container2 = ProviderContainer(
          overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
        );
        addTearDown(container2.dispose);
        expect(container2.read(authProvider).isAuthenticated, isTrue);
        expect(
          container2.read(authProvider).currentUser?.email,
          'samira@uni.edu',
        );

        await container2.read(authProvider.notifier).logout();
        expect(container2.read(authProvider).isAuthenticated, isFalse);

        final wrongErr = await container2
            .read(authProvider.notifier)
            .login(email: 'samira@uni.edu', password: 'WrongPassword');
        expect(wrongErr, AuthErrorCode.invalidCredentials);
        expect(container2.read(authProvider).isAuthenticated, isFalse);

        final okErr = await container2
            .read(authProvider.notifier)
            .login(email: 'samira@uni.edu', password: secret);
        expect(okErr, isNull);
        expect(container2.read(authProvider).isAuthenticated, isTrue);
      },
    );
  });

  group('Theme persistence', () {
    test('persists theme mode across container restarts', () async {
      final container1 = ProviderContainer(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      );
      addTearDown(container1.dispose);

      await container1
          .read(themeModeProvider.notifier)
          .setThemeMode(ThemeMode.light);
      expect(container1.read(themeModeProvider), ThemeMode.light);

      final container2 = ProviderContainer(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      );
      addTearDown(container2.dispose);
      expect(container2.read(themeModeProvider), ThemeMode.light);
    });
  });

  group('Task CRUD, persistence, focus timer & dashboard statistics', () {
    test(
      'task CRUD persists and updates dashboard statistics accurately',
      () async {
        final container = ProviderContainer(
          overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
        );
        addTearDown(container.dispose);
        await container.read(authProvider.notifier).loginWithDemoAccount();

        final course = (await container
            .read(coursesProvider.notifier)
            .addCourse(
              name: 'Algorithms',
              code: 'CS 240',
              instructor: 'Prof. Reid',
              creditHours: 4.0,
              colorValue: 0xFF6366F1,
              location: 'Room 10',
              gradeLetter: 'A',
            ))!;

        final now = DateTime.now();
        final t1 = (await container
            .read(tasksProvider.notifier)
            .addTask(
              title: 'Homework 1',
              courseId: course.id,
              dueDate: now,
              priority: TaskPriority.high,
            ))!;
        final t2 = (await container
            .read(tasksProvider.notifier)
            .addTask(
              title: 'Overdue Quiz',
              courseId: course.id,
              dueDate: now.subtract(const Duration(days: 2)),
              priority: TaskPriority.medium,
            ))!;

        var stats = container.read(dashboardStatsProvider);
        expect(stats.courseCount, 1);
        expect(stats.gpa, closeTo(4.0, 0.001));
        expect(stats.totalTasksCount, 2);
        expect(stats.completedTasksCount, 0);
        expect(stats.overdueTaskCount, 1);

        await container.read(tasksProvider.notifier).toggleComplete(t1.id);
        stats = container.read(dashboardStatsProvider);
        expect(stats.completedTasksCount, 1);
        expect(stats.weeklyCompletedCount, 1);

        await container
            .read(tasksProvider.notifier)
            .updateTask(t2.copyWith(title: 'Updated Quiz'));
        expect(
          container.read(tasksProvider).any((t) => t.title == 'Updated Quiz'),
          isTrue,
        );

        final restarted = ProviderContainer(
          overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
        );
        addTearDown(restarted.dispose);
        expect(restarted.read(tasksProvider).length, 2);
        expect(
          restarted.read(tasksProvider).where((t) => t.isCompleted).length,
          1,
        );

        await restarted.read(tasksProvider.notifier).deleteTask(t2.id);
        expect(restarted.read(tasksProvider).length, 1);
        expect(restarted.read(dashboardStatsProvider).overdueTaskCount, 0);
      },
    );

    test('focus timer recovers from background elapsed timestamps', () async {
      final container = ProviderContainer(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      );
      addTearDown(container.dispose);
      await container.read(authProvider.notifier).loginWithDemoAccount();

      final notifier = container.read(focusProvider.notifier);
      await notifier.updateDurations(studyMinutes: 1, breakMinutes: 5);
      notifier.start();
      expect(container.read(focusProvider).isRunning, isTrue);

      final halfWay = DateTime.now().add(const Duration(seconds: 30));
      await notifier.syncWithClock(now: halfWay);
      expect(
        container.read(focusProvider).remainingSeconds,
        inInclusiveRange(29, 31),
      );

      final pastEnd = DateTime.now().add(const Duration(seconds: 65));
      await notifier.syncWithClock(now: pastEnd);
      final after = container.read(focusProvider);
      expect(after.isRunning, isFalse);
      expect(after.history.length, 1);
      expect(after.history.first.durationMinutes, 1);
    });
  });
}
