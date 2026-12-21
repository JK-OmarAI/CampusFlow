import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/utils/id_generator.dart';
import '../models/task_item.dart';
import '../services/demo_seed_service.dart';
import '../services/storage_service.dart';
import 'auth_provider.dart';
import 'storage_provider.dart';

class TasksNotifier extends Notifier<List<TaskItem>> {
  String? get _userId => ref.read(authProvider).currentUser?.id;

  @override
  List<TaskItem> build() {
    final storage = ref.watch(storageServiceProvider);
    final userId = ref.watch(authProvider.select((s) => s.currentUser?.id));
    if (userId == null) return [];
    final key = StorageService.scopedKey(StorageService.keyTasks, userId);
    return storage.readJsonList(key).map(TaskItem.fromJson).toList();
  }

  Future<bool> _persist(List<TaskItem> items) async {
    final userId = _userId;
    if (userId == null) return false;
    final previous = state;
    state = items;
    try {
      final storage = ref.read(storageServiceProvider);
      final key = StorageService.scopedKey(StorageService.keyTasks, userId);
      await storage.writeJsonList(key, items.map((t) => t.toJson()).toList());
      return true;
    } on StorageException catch (e) {
      state = previous;
      ref.read(storageErrorProvider.notifier).state = e.message;
      return false;
    }
  }

  Future<TaskItem?> addTask({
    required String title,
    String description = '',
    String? courseId,
    required DateTime dueDate,
    TaskPriority priority = TaskPriority.medium,
  }) async {
    final task = TaskItem(
      id: IdGenerator.next('tsk'),
      title: title.trim(),
      description: description.trim(),
      courseId: courseId,
      dueDate: dueDate,
      priority: priority,
      isCompleted: false,
      isSample: false,
    );
    final ok = await _persist([...state, task]);
    return ok ? task : null;
  }

  Future<bool> updateTask(TaskItem updated) async {
    final next = state.map((t) => t.id == updated.id ? updated : t).toList();
    return _persist(next);
  }

  Future<bool> toggleComplete(String taskId) async {
    final now = DateTime.now();
    final next = state.map((t) {
      if (t.id != taskId) return t;
      final completed = !t.isCompleted;
      return t.copyWith(
        isCompleted: completed,
        completedAt: completed ? now : null,
        clearCompletedAt: !completed,
      );
    }).toList();
    return _persist(next);
  }

  Future<bool> deleteTask(String taskId) async {
    return _persist(state.where((t) => t.id != taskId).toList());
  }

  /// Called when a course is deleted so student tasks are preserved as General.
  Future<void> unlinkCourse(String courseId) async {
    var changed = false;
    final next = state.map((t) {
      if (t.courseId == courseId) {
        changed = true;
        return t.copyWith(clearCourse: true);
      }
      return t;
    }).toList();
    if (changed) {
      await _persist(next);
    }
  }

  Future<void> loadSampleTasks(DateTime now) async {
    final existingIds = state.map((t) => t.id).toSet();
    final samples = DemoSeedService.sampleTasks(now)
        .where((t) => !existingIds.contains(t.id))
        .toList();
    if (samples.isEmpty) return;
    await _persist([...state, ...samples]);
  }

  Future<void> removeSampleTasks() async {
    await _persist(state.where((t) => !t.isSample).toList());
  }

  Future<void> clearAll() async {
    await _persist([]);
  }
}

final tasksProvider = NotifierProvider<TasksNotifier, List<TaskItem>>(
  TasksNotifier.new,
);
