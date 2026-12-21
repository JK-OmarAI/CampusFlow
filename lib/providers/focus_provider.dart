import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/utils/id_generator.dart';
import '../models/focus_session.dart';
import '../services/demo_seed_service.dart';
import '../services/storage_service.dart';
import 'auth_provider.dart';
import 'storage_provider.dart';

class FocusTimerState {
  final int studyMinutes;
  final int breakMinutes;
  final FocusMode mode;
  final int remainingSeconds;
  final bool isRunning;
  final DateTime? targetEndTime;
  final String? selectedCourseId;
  final List<FocusSession> history;
  final int completedNoticeId;

  const FocusTimerState({
    this.studyMinutes = 25,
    this.breakMinutes = 5,
    this.mode = FocusMode.study,
    this.remainingSeconds = 25 * 60,
    this.isRunning = false,
    this.targetEndTime,
    this.selectedCourseId,
    this.history = const [],
    this.completedNoticeId = 0,
  });

  int get totalModeSeconds =>
      (mode == FocusMode.study ? studyMinutes : breakMinutes) * 60;

  double get progress {
    final total = totalModeSeconds;
    if (total <= 0) return 0;
    return (1.0 - (remainingSeconds / total)).clamp(0.0, 1.0);
  }

  FocusTimerState copyWith({
    int? studyMinutes,
    int? breakMinutes,
    FocusMode? mode,
    int? remainingSeconds,
    bool? isRunning,
    DateTime? targetEndTime,
    bool clearTargetEndTime = false,
    String? selectedCourseId,
    bool clearSelectedCourse = false,
    List<FocusSession>? history,
    int? completedNoticeId,
  }) {
    return FocusTimerState(
      studyMinutes: studyMinutes ?? this.studyMinutes,
      breakMinutes: breakMinutes ?? this.breakMinutes,
      mode: mode ?? this.mode,
      remainingSeconds: remainingSeconds ?? this.remainingSeconds,
      isRunning: isRunning ?? this.isRunning,
      targetEndTime: clearTargetEndTime
          ? null
          : (targetEndTime ?? this.targetEndTime),
      selectedCourseId: clearSelectedCourse
          ? null
          : (selectedCourseId ?? this.selectedCourseId),
      history: history ?? this.history,
      completedNoticeId: completedNoticeId ?? this.completedNoticeId,
    );
  }
}

/// Timestamp-driven Pomodoro timer notifier with user-scoped storage and
/// full timer state persistence across app restarts.
class FocusTimerNotifier extends Notifier<FocusTimerState> {
  Timer? _timer;

  String? get _userId => ref.read(authProvider).currentUser?.id;

  @override
  FocusTimerState build() {
    var disposed = false;
    ref.onDispose(() {
      disposed = true;
      _timer?.cancel();
      _timer = null;
    });

    final storage = ref.watch(storageServiceProvider);
    final userId = ref.watch(authProvider.select((s) => s.currentUser?.id));
    if (userId == null) {
      return const FocusTimerState();
    }

    final historyKey = StorageService.scopedKey(
      StorageService.keyFocusSessions,
      userId,
    );
    final settingsKey = StorageService.scopedKey(
      StorageService.keyFocusSettings,
      userId,
    );
    final timerStateKey = StorageService.scopedKey(
      StorageService.keyFocusTimerState,
      userId,
    );

    final history =
        storage.readJsonList(historyKey).map(FocusSession.fromJson).toList()
          ..sort((a, b) => b.completedAt.compareTo(a.completedAt));

    final settings = storage.readJsonMap(settingsKey);
    final studyMin = ((settings?['studyMinutes'] as int?) ?? 25).clamp(1, 180);
    final breakMin = ((settings?['breakMinutes'] as int?) ?? 5).clamp(1, 60);

    // Restore persisted timer state safely across restarts.
    final saved = storage.readJsonMap(timerStateKey);
    FocusMode mode = FocusMode.study;
    int remainingSeconds = studyMin * 60;
    bool isRunning = false;
    DateTime? targetEndTime;
    String? selectedCourseId;
    var restoredHistory = history;

    if (saved != null) {
      mode = saved['mode'] == FocusMode.shortBreak.name
          ? FocusMode.shortBreak
          : FocusMode.study;
      selectedCourseId = saved['selectedCourseId'] as String?;
      final defaultSecs = (mode == FocusMode.study ? studyMin : breakMin) * 60;
      remainingSeconds = ((saved['remainingSeconds'] as int?) ?? defaultSecs)
          .clamp(0, defaultSecs);
      final savedRunning = (saved['isRunning'] as bool?) ?? false;
      final savedTargetRaw = saved['targetEndTime'] as String?;
      final parsedTarget = savedTargetRaw != null
          ? DateTime.tryParse(savedTargetRaw)
          : null;

      if (savedRunning && parsedTarget != null) {
        final diffMs = parsedTarget.difference(DateTime.now()).inMilliseconds;
        if (diffMs > 0) {
          isRunning = true;
          targetEndTime = parsedTarget;
          remainingSeconds = (diffMs / 1000).ceil().clamp(1, defaultSecs);
          // Restart ticker safely on next microtask after build completes.
          Future.microtask(() {
            if (!disposed && state.isRunning) _startTicker();
          });
        } else {
          // Session elapsed while the app was closed: record completion safely.
          final completed = FocusSession(
            id: IdGenerator.next('foc'),
            courseId: selectedCourseId,
            durationMinutes: mode == FocusMode.study ? studyMin : breakMin,
            completedAt: parsedTarget,
            mode: mode,
            isSample: false,
          );
          restoredHistory = [completed, ...history];
          mode = mode == FocusMode.study
              ? FocusMode.shortBreak
              : FocusMode.study;
          remainingSeconds =
              (mode == FocusMode.study ? studyMin : breakMin) * 60;
          isRunning = false;
          targetEndTime = null;
          Future.microtask(() async {
            if (disposed) return;
            await _persistHistory(restoredHistory);
            if (disposed) return;
            await _persistTimerState();
          });
        }
      }
    }

    return FocusTimerState(
      studyMinutes: studyMin,
      breakMinutes: breakMin,
      mode: mode,
      remainingSeconds: remainingSeconds,
      isRunning: isRunning,
      targetEndTime: targetEndTime,
      selectedCourseId: selectedCourseId,
      history: restoredHistory,
    );
  }

  Future<void> _persistTimerState() async {
    final userId = _userId;
    if (userId == null) return;
    try {
      final storage = ref.read(storageServiceProvider);
      final key = StorageService.scopedKey(
        StorageService.keyFocusTimerState,
        userId,
      );
      await storage.writeJsonMap(key, {
        'mode': state.mode.name,
        'remainingSeconds': state.remainingSeconds,
        'isRunning': state.isRunning,
        'targetEndTime': state.targetEndTime?.toIso8601String(),
        'selectedCourseId': state.selectedCourseId,
      });
    } on StorageException catch (e) {
      ref.read(storageErrorProvider.notifier).state = e.message;
    }
  }

  void start() {
    if (state.isRunning) return;
    final seconds = state.remainingSeconds > 0
        ? state.remainingSeconds
        : state.totalModeSeconds;
    final target = DateTime.now().add(Duration(seconds: seconds));

    state = state.copyWith(
      isRunning: true,
      remainingSeconds: seconds,
      targetEndTime: target,
    );
    _startTicker();
    _persistTimerState();
  }

  void pause() {
    if (!state.isRunning) return;
    _timer?.cancel();
    _timer = null;
    final remaining = _computeRemainingSeconds(DateTime.now());
    state = state.copyWith(
      isRunning: false,
      remainingSeconds: remaining > 0 ? remaining : 0,
      clearTargetEndTime: true,
    );
    _persistTimerState();
  }

  void resume() {
    if (state.isRunning) return;
    start();
  }

  void reset() {
    _timer?.cancel();
    _timer = null;
    state = state.copyWith(
      isRunning: false,
      remainingSeconds: state.totalModeSeconds,
      clearTargetEndTime: true,
    );
    _persistTimerState();
  }

  void switchMode(FocusMode newMode) {
    _timer?.cancel();
    _timer = null;
    final seconds =
        (newMode == FocusMode.study ? state.studyMinutes : state.breakMinutes) *
        60;
    state = state.copyWith(
      mode: newMode,
      isRunning: false,
      remainingSeconds: seconds,
      clearTargetEndTime: true,
    );
    _persistTimerState();
  }

  void selectCourse(String? courseId) {
    state = courseId == null
        ? state.copyWith(clearSelectedCourse: true)
        : state.copyWith(selectedCourseId: courseId);
    _persistTimerState();
  }

  Future<bool> updateDurations({
    required int studyMinutes,
    required int breakMinutes,
  }) async {
    final userId = _userId;
    if (userId == null) return false;
    _timer?.cancel();
    _timer = null;
    final safeStudy = studyMinutes.clamp(1, 180);
    final safeBreak = breakMinutes.clamp(1, 60);
    final newRemaining =
        (state.mode == FocusMode.study ? safeStudy : safeBreak) * 60;

    final previous = state;
    state = state.copyWith(
      studyMinutes: safeStudy,
      breakMinutes: safeBreak,
      isRunning: false,
      remainingSeconds: newRemaining,
      clearTargetEndTime: true,
    );

    try {
      final storage = ref.read(storageServiceProvider);
      final key = StorageService.scopedKey(
        StorageService.keyFocusSettings,
        userId,
      );
      await storage.writeJsonMap(key, {
        'studyMinutes': safeStudy,
        'breakMinutes': safeBreak,
      });
      await _persistTimerState();
      return true;
    } on StorageException catch (e) {
      state = previous;
      ref.read(storageErrorProvider.notifier).state = e.message;
      return false;
    }
  }

  /// Synchronizes the timer with wall-clock time. Called every second while
  /// active and whenever the app resumes from background.
  Future<void> syncWithClock({DateTime? now}) async {
    if (!state.isRunning || state.targetEndTime == null) return;
    final current = now ?? DateTime.now();
    final remaining = _computeRemainingSeconds(current);

    if (remaining <= 0) {
      await _completeCurrentSession(completedAt: state.targetEndTime!);
    } else if (remaining != state.remainingSeconds) {
      state = state.copyWith(remainingSeconds: remaining);
    }
  }

  int _computeRemainingSeconds(DateTime now) {
    final target = state.targetEndTime;
    if (target == null) return state.remainingSeconds;
    final diffMs = target.difference(now).inMilliseconds;
    if (diffMs <= 0) return 0;
    return (diffMs / 1000).ceil();
  }

  void _startTicker() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      syncWithClock();
    });
  }

  Future<void> _completeCurrentSession({required DateTime completedAt}) async {
    _timer?.cancel();
    _timer = null;

    final durationMin = state.mode == FocusMode.study
        ? state.studyMinutes
        : state.breakMinutes;

    final session = FocusSession(
      id: IdGenerator.next('foc'),
      courseId: state.selectedCourseId,
      durationMinutes: durationMin,
      completedAt: completedAt,
      mode: state.mode,
      isSample: false,
    );

    final updatedHistory = [session, ...state.history];
    final nextMode = state.mode == FocusMode.study
        ? FocusMode.shortBreak
        : FocusMode.study;
    final nextSeconds =
        (nextMode == FocusMode.study
            ? state.studyMinutes
            : state.breakMinutes) *
        60;

    state = state.copyWith(
      isRunning: false,
      mode: nextMode,
      remainingSeconds: nextSeconds,
      clearTargetEndTime: true,
      history: updatedHistory,
      completedNoticeId: state.completedNoticeId + 1,
    );

    await _persistHistory(updatedHistory);
    await _persistTimerState();
  }

  Future<void> deleteSession(String sessionId) async {
    final next = state.history.where((s) => s.id != sessionId).toList();
    final previous = state;
    state = state.copyWith(history: next);
    final ok = await _persistHistory(next);
    if (!ok) state = previous;
  }

  Future<void> unlinkCourse(String courseId) async {
    var changed = false;
    final next = state.history.map((s) {
      if (s.courseId == courseId) {
        changed = true;
        return s.copyWith(clearCourse: true);
      }
      return s;
    }).toList();

    final clearSelected = state.selectedCourseId == courseId;
    if (changed || clearSelected) {
      state = state.copyWith(history: next, clearSelectedCourse: clearSelected);
      if (changed) {
        await _persistHistory(next);
      }
      if (clearSelected) {
        await _persistTimerState();
      }
    }
  }

  Future<void> loadSampleSessions(DateTime now) async {
    final existingIds = state.history.map((s) => s.id).toSet();
    final samples = DemoSeedService.sampleFocusSessions(now)
        .where((s) => !existingIds.contains(s.id))
        .toList();
    if (samples.isEmpty) return;
    final merged = [...state.history, ...samples]
      ..sort((a, b) => b.completedAt.compareTo(a.completedAt));
    state = state.copyWith(history: merged);
    await _persistHistory(merged);
  }

  Future<void> removeSampleSessions() async {
    final next = state.history.where((s) => !s.isSample).toList();
    state = state.copyWith(history: next);
    await _persistHistory(next);
  }

  Future<void> clearAllHistory() async {
    _timer?.cancel();
    _timer = null;
    state = state.copyWith(
      history: [],
      isRunning: false,
      remainingSeconds: state.totalModeSeconds,
      clearTargetEndTime: true,
    );
    await _persistHistory([]);
    await _persistTimerState();
  }

  Future<bool> _persistHistory(List<FocusSession> items) async {
    final userId = _userId;
    if (userId == null) return false;
    try {
      final storage = ref.read(storageServiceProvider);
      final key = StorageService.scopedKey(
        StorageService.keyFocusSessions,
        userId,
      );
      await storage.writeJsonList(key, items.map((s) => s.toJson()).toList());
      return true;
    } on StorageException catch (e) {
      ref.read(storageErrorProvider.notifier).state = e.message;
      return false;
    }
  }
}

final focusProvider = NotifierProvider<FocusTimerNotifier, FocusTimerState>(
  FocusTimerNotifier.new,
);
