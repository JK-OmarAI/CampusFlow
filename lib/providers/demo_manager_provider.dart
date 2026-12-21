import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../services/demo_seed_service.dart';
import '../services/storage_service.dart';
import 'auth_provider.dart';
import 'courses_provider.dart';
import 'focus_provider.dart';
import 'library_provider.dart';
import 'schedule_provider.dart';
import 'storage_provider.dart';
import 'tasks_provider.dart';

/// Coordinates per-user demo seeding, sample data management, and clear-all.
class DemoDataManager {
  final Ref _ref;

  DemoDataManager(this._ref);

  /// Seeds realistic demo records strictly once for the built-in Demo Student
  /// account so new user accounts start clean and isolated.
  Future<void> seedOnceForDemoUserIfNeeded() async {
    final userId = _ref.read(authProvider).currentUser?.id;
    if (userId != DemoSeedService.demoUserId) return;

    final storage = _ref.read(storageServiceProvider);
    if (storage.hasSeededDemoForUser(userId!)) return;

    await loadSampleData();
    try {
      await storage.markDemoSeededForUser(userId);
    } on StorageException catch (e) {
      _ref.read(storageErrorProvider.notifier).state = e.message;
    }
  }

  /// Loads sample records for the active user without duplicating existing IDs.
  Future<void> loadSampleData() async {
    if (_ref.read(authProvider).currentUser == null) return;
    final now = DateTime.now();
    await _ref.read(coursesProvider.notifier).loadSampleCourses();
    await _ref.read(scheduleProvider.notifier).loadSampleSchedule(now);
    await _ref.read(tasksProvider.notifier).loadSampleTasks(now);
    await _ref.read(focusProvider.notifier).loadSampleSessions(now);
    await _ref.read(libraryProvider.notifier).loadSampleFavorites();
  }

  /// Removes only records marked `isSample: true`, preserving user records.
  Future<void> removeSampleDataOnly() async {
    await _ref.read(scheduleProvider.notifier).removeSampleSchedule();
    await _ref.read(tasksProvider.notifier).removeSampleTasks();
    await _ref.read(focusProvider.notifier).removeSampleSessions();
    await _ref.read(libraryProvider.notifier).removeSampleFavorites();
    await _ref.read(coursesProvider.notifier).removeSampleCourses();
  }

  /// Clears all local academic data for the active user only.
  Future<void> clearAllData() async {
    final userId = _ref.read(authProvider).currentUser?.id;
    await _ref.read(scheduleProvider.notifier).clearAll();
    await _ref.read(tasksProvider.notifier).clearAll();
    await _ref.read(focusProvider.notifier).clearAllHistory();
    await _ref.read(libraryProvider.notifier).clearFavorites();
    await _ref.read(coursesProvider.notifier).clearAll();
    if (userId != null) {
      try {
        await _ref
            .read(storageServiceProvider)
            .clearAcademicDataForUser(userId);
      } on StorageException catch (e) {
        _ref.read(storageErrorProvider.notifier).state = e.message;
      }
    }
  }
}

final demoDataManagerProvider = Provider<DemoDataManager>((ref) {
  return DemoDataManager(ref);
});
