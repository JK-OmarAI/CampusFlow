import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/utils/id_generator.dart';
import '../models/course.dart';
import '../services/demo_seed_service.dart';
import '../services/storage_service.dart';
import 'auth_provider.dart';
import 'focus_provider.dart';
import 'schedule_provider.dart';
import 'storage_provider.dart';
import 'tasks_provider.dart';

class CoursesNotifier extends Notifier<List<Course>> {
  String? get _userId => ref.read(authProvider).currentUser?.id;

  @override
  List<Course> build() {
    final storage = ref.watch(storageServiceProvider);
    final userId = ref.watch(authProvider.select((s) => s.currentUser?.id));
    if (userId == null) return [];
    final key = StorageService.scopedKey(StorageService.keyCourses, userId);
    return storage.readJsonList(key).map(Course.fromJson).toList();
  }

  Future<bool> _persist(List<Course> items) async {
    final userId = _userId;
    if (userId == null) return false;
    final previous = state;
    state = items;
    try {
      final storage = ref.read(storageServiceProvider);
      final key = StorageService.scopedKey(StorageService.keyCourses, userId);
      await storage.writeJsonList(key, items.map((c) => c.toJson()).toList());
      return true;
    } on StorageException catch (e) {
      state = previous;
      ref.read(storageErrorProvider.notifier).state = e.message;
      return false;
    }
  }

  Future<Course?> addCourse({
    required String name,
    required String code,
    required String instructor,
    required double creditHours,
    required int colorValue,
    required String location,
    String? gradeLetter,
  }) async {
    final course = Course(
      id: IdGenerator.next('crs'),
      name: name.trim(),
      code: code.trim(),
      instructor: instructor.trim(),
      creditHours: creditHours,
      colorValue: colorValue,
      location: location.trim(),
      gradeLetter: gradeLetter,
      isSample: false,
    );
    final ok = await _persist([...state, course]);
    return ok ? course : null;
  }

  Future<bool> updateCourse(Course updated) async {
    final next = state.map((c) => c.id == updated.id ? updated : c).toList();
    return _persist(next);
  }

  Future<bool> recordAttendance(
    String courseId, {
    required bool attended,
  }) async {
    final next = state.map((c) {
      if (c.id != courseId) return c;
      return c.copyWith(
        attendedClasses: c.attendedClasses + (attended ? 1 : 0),
        totalClasses: c.totalClasses + 1,
      );
    }).toList();
    return _persist(next);
  }

  Future<bool> resetAttendance(String courseId) async {
    final next = state.map((c) {
      if (c.id != courseId) return c;
      return c.copyWith(attendedClasses: 0, totalClasses: 0);
    }).toList();
    return _persist(next);
  }

  Future<bool> updateGrade(String courseId, String? gradeLetter) async {
    final next = state.map((c) {
      if (c.id != courseId) return c;
      return gradeLetter == null
          ? c.copyWith(clearGrade: true)
          : c.copyWith(gradeLetter: gradeLetter);
    }).toList();
    return _persist(next);
  }

  /// Course deletion cascade policy:
  /// 1. Removes schedule entries linked to this course.
  /// 2. Unlinks tasks from this course (keeps tasks as General).
  /// 3. Unlinks focus sessions from this course (preserves study history).
  /// 4. Removes the course itself.
  Future<void> deleteCourse(String courseId) async {
    await ref.read(scheduleProvider.notifier).deleteByCourseId(courseId);
    await ref.read(tasksProvider.notifier).unlinkCourse(courseId);
    await ref.read(focusProvider.notifier).unlinkCourse(courseId);
    final next = state.where((c) => c.id != courseId).toList();
    await _persist(next);
  }

  Future<void> loadSampleCourses() async {
    final existingIds = state.map((c) => c.id).toSet();
    final samples = DemoSeedService.sampleCourses()
        .where((c) => !existingIds.contains(c.id))
        .toList();
    if (samples.isEmpty) return;
    await _persist([...state, ...samples]);
  }

  Future<void> removeSampleCourses() async {
    final sampleIds = state.where((c) => c.isSample).map((c) => c.id).toSet();
    for (final id in sampleIds) {
      await ref.read(scheduleProvider.notifier).deleteByCourseId(id);
      await ref.read(tasksProvider.notifier).unlinkCourse(id);
      await ref.read(focusProvider.notifier).unlinkCourse(id);
    }
    await _persist(state.where((c) => !c.isSample).toList());
  }

  Future<void> clearAll() async {
    await _persist([]);
  }
}

final coursesProvider = NotifierProvider<CoursesNotifier, List<Course>>(
  CoursesNotifier.new,
);
