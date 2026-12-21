import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/utils/id_generator.dart';
import '../models/schedule_entry.dart';
import '../services/demo_seed_service.dart';
import '../services/storage_service.dart';
import 'auth_provider.dart';
import 'storage_provider.dart';

class ScheduleNotifier extends Notifier<List<ScheduleEntry>> {
  String? get _userId => ref.read(authProvider).currentUser?.id;

  @override
  List<ScheduleEntry> build() {
    final storage = ref.watch(storageServiceProvider);
    final userId = ref.watch(authProvider.select((s) => s.currentUser?.id));
    if (userId == null) return [];
    final key = StorageService.scopedKey(StorageService.keySchedule, userId);
    final items = storage
        .readJsonList(key)
        .map(ScheduleEntry.fromJson)
        .toList();
    return _sortChronologically(items);
  }

  static List<ScheduleEntry> _sortChronologically(List<ScheduleEntry> items) {
    final copy = [...items];
    copy.sort((a, b) {
      final dayCmp = a.dayOfWeek.compareTo(b.dayOfWeek);
      if (dayCmp != 0) return dayCmp;
      final startCmp = a.startMinutes.compareTo(b.startMinutes);
      if (startCmp != 0) return startCmp;
      return a.endMinutes.compareTo(b.endMinutes);
    });
    return copy;
  }

  Future<bool> _persist(List<ScheduleEntry> items) async {
    final userId = _userId;
    if (userId == null) return false;
    final previous = state;
    final sorted = _sortChronologically(items);
    state = sorted;
    try {
      final storage = ref.read(storageServiceProvider);
      final key = StorageService.scopedKey(StorageService.keySchedule, userId);
      await storage.writeJsonList(key, sorted.map((e) => e.toJson()).toList());
      return true;
    } on StorageException catch (e) {
      state = previous;
      ref.read(storageErrorProvider.notifier).state = e.message;
      return false;
    }
  }

  /// Returns all existing schedule entries that overlap with [candidate].
  List<ScheduleEntry> findOverlaps(ScheduleEntry candidate) {
    return state.where((existing) => existing.overlapsWith(candidate)).toList();
  }

  /// Returns the set of entry IDs that conflict with at least one other entry.
  Set<String> get conflictingEntryIds {
    final ids = <String>{};
    for (var i = 0; i < state.length; i++) {
      for (var j = i + 1; j < state.length; j++) {
        if (state[i].overlapsWith(state[j])) {
          ids.add(state[i].id);
          ids.add(state[j].id);
        }
      }
    }
    return ids;
  }

  Future<ScheduleEntry?> addEntry({
    required String courseId,
    required int dayOfWeek,
    required int startMinutes,
    required int endMinutes,
    required String location,
    String note = '',
  }) async {
    final entry = ScheduleEntry(
      id: IdGenerator.next('sch'),
      courseId: courseId,
      dayOfWeek: dayOfWeek,
      startMinutes: startMinutes,
      endMinutes: endMinutes,
      location: location.trim(),
      note: note.trim(),
      isSample: false,
    );
    final ok = await _persist([...state, entry]);
    return ok ? entry : null;
  }

  Future<bool> updateEntry(ScheduleEntry updated) async {
    final next = state.map((e) => e.id == updated.id ? updated : e).toList();
    return _persist(next);
  }

  Future<bool> deleteEntry(String entryId) async {
    return _persist(state.where((e) => e.id != entryId).toList());
  }

  Future<void> deleteByCourseId(String courseId) async {
    final next = state.where((e) => e.courseId != courseId).toList();
    if (next.length == state.length) return;
    await _persist(next);
  }

  Future<void> loadSampleSchedule(DateTime now) async {
    final existingIds = state.map((e) => e.id).toSet();
    final samples = DemoSeedService.sampleSchedule(now)
        .where((e) => !existingIds.contains(e.id))
        .toList();
    if (samples.isEmpty) return;
    await _persist([...state, ...samples]);
  }

  Future<void> removeSampleSchedule() async {
    await _persist(state.where((e) => !e.isSample).toList());
  }

  Future<void> clearAll() async {
    await _persist([]);
  }
}

final scheduleProvider =
    NotifierProvider<ScheduleNotifier, List<ScheduleEntry>>(
      ScheduleNotifier.new,
    );
