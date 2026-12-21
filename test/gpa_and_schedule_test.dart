import 'package:campusflow/core/utils/gpa_scale.dart';
import 'package:campusflow/models/schedule_entry.dart';
import 'package:campusflow/providers/auth_provider.dart';
import 'package:campusflow/providers/courses_provider.dart';
import 'package:campusflow/providers/schedule_provider.dart';
import 'package:campusflow/providers/storage_provider.dart';
import 'package:campusflow/providers/tasks_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('GpaScale weighted GPA calculation', () {
    test('calculates credit-weighted GPA accurately', () {
      const entries = [
        GpaEntry(label: 'CS 301', creditHours: 3.0, gradeLetter: 'A'), // 12.0
        GpaEntry(label: 'CS 240', creditHours: 4.0, gradeLetter: 'B'), // 12.0
        GpaEntry(label: 'DES 215', creditHours: 3.0, gradeLetter: 'A-'), // 11.1
      ];
      final gpa = GpaScale.calculateWeightedGpa(entries);
      expect(gpa, closeTo(3.51, 0.001));
    });

    test('returns 0.0 for empty or invalid entries', () {
      expect(GpaScale.calculateWeightedGpa(const []), 0.0);
      expect(
        GpaScale.calculateWeightedGpa(const [
          GpaEntry(label: 'Invalid', creditHours: 0, gradeLetter: 'A'),
          GpaEntry(label: 'Unknown Grade', creditHours: 3, gradeLetter: 'Z'),
        ]),
        0.0,
      );
    });
  });

  group('Schedule chronological ordering, overlap detection & cascade', () {
    late SharedPreferences prefs;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      prefs = await SharedPreferences.getInstance();
    });

    test(
      'sorts schedule entries chronologically by day and start time',
      () async {
        final container = ProviderContainer(
          overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
        );
        addTearDown(container.dispose);
        await container.read(authProvider.notifier).loginWithDemoAccount();

        final notifier = container.read(scheduleProvider.notifier);
        await notifier.addEntry(
          courseId: 'c1',
          dayOfWeek: 3,
          startMinutes: 14 * 60,
          endMinutes: 15 * 60,
          location: 'Hall C',
        );
        await notifier.addEntry(
          courseId: 'c1',
          dayOfWeek: 1,
          startMinutes: 11 * 60,
          endMinutes: 12 * 60,
          location: 'Hall B',
        );
        await notifier.addEntry(
          courseId: 'c1',
          dayOfWeek: 1,
          startMinutes: 9 * 60,
          endMinutes: 10 * 60,
          location: 'Hall A',
        );

        final sorted = container.read(scheduleProvider);
        expect(sorted.length, 3);
        expect(sorted[0].dayOfWeek, 1);
        expect(sorted[0].startMinutes, 9 * 60);
        expect(sorted[1].dayOfWeek, 1);
        expect(sorted[1].startMinutes, 11 * 60);
        expect(sorted[2].dayOfWeek, 3);
        expect(sorted[2].startMinutes, 14 * 60);
      },
    );

    test(
      'detects overlapping sessions and ignores adjacent sessions',
      () async {
        final container = ProviderContainer(
          overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
        );
        addTearDown(container.dispose);
        await container.read(authProvider.notifier).loginWithDemoAccount();

        final notifier = container.read(scheduleProvider.notifier);
        final e1 = (await notifier.addEntry(
          courseId: 'c1',
          dayOfWeek: 2,
          startMinutes: 9 * 60,
          endMinutes: 10 * 60 + 30,
          location: 'Room 101',
        ))!;
        final adjacent = (await notifier.addEntry(
          courseId: 'c2',
          dayOfWeek: 2,
          startMinutes: 10 * 60 + 30,
          endMinutes: 12 * 60,
          location: 'Room 102',
        ))!;
        expect(notifier.conflictingEntryIds, isEmpty);

        const candidate = ScheduleEntry(
          id: 'candidate',
          courseId: 'c3',
          dayOfWeek: 2,
          startMinutes: 10 * 60,
          endMinutes: 11 * 60,
          location: 'Room 103',
        );
        final overlaps = notifier.findOverlaps(candidate);
        expect(overlaps.map((e) => e.id), containsAll([e1.id, adjacent.id]));
      },
    );

    test(
      'deleting a course removes its schedule entries and unlinks tasks',
      () async {
        final container = ProviderContainer(
          overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
        );
        addTearDown(container.dispose);
        await container.read(authProvider.notifier).loginWithDemoAccount();

        final course = (await container
            .read(coursesProvider.notifier)
            .addCourse(
              name: 'Operating Systems',
              code: 'CS 350',
              instructor: 'Dr. Lin',
              creditHours: 3.0,
              colorValue: 0xFF6366F1,
              location: 'Hall 1',
              gradeLetter: 'A',
            ))!;

        await container
            .read(scheduleProvider.notifier)
            .addEntry(
              courseId: course.id,
              dayOfWeek: 1,
              startMinutes: 9 * 60,
              endMinutes: 10 * 60,
              location: 'Hall 1',
            );

        final task = (await container
            .read(tasksProvider.notifier)
            .addTask(
              title: 'Kernel Lab',
              courseId: course.id,
              dueDate: DateTime.now().add(const Duration(days: 2)),
            ))!;

        await container.read(coursesProvider.notifier).deleteCourse(course.id);

        expect(container.read(coursesProvider), isEmpty);
        expect(container.read(scheduleProvider), isEmpty);
        final remainingTasks = container.read(tasksProvider);
        expect(remainingTasks.length, 1);
        expect(remainingTasks.first.id, task.id);
        expect(remainingTasks.first.courseId, isNull);
      },
    );
  });
}
