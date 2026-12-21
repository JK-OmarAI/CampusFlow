import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/l10n/app_localizations.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/date_time_utils.dart';
import '../../core/utils/validators.dart';
import '../../core/widgets/sample_badge.dart';
import '../../core/widgets/section_header.dart';
import '../../models/course.dart';
import '../../models/focus_session.dart';
import '../../providers/courses_provider.dart';
import '../../providers/focus_provider.dart';

class FocusTimerScreen extends ConsumerWidget {
  const FocusTimerScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final timerState = ref.watch(focusProvider);
    final notifier = ref.read(focusProvider.notifier);
    final courses = ref.watch(coursesProvider);

    final l10n = context.l10n;
    final isAr = l10n.isArabic;

    final courseById = <String, Course>{for (final c in courses) c.id: c};

    ref.listen<int>(focusProvider.select((s) => s.completedNoticeId), (
      prev,
      next,
    ) {
      if (prev != null && next > prev) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(l10n.sessionCompletedToast)));
      }
    });

    final accent = timerState.mode == FocusMode.study
        ? AppColors.indigo
        : AppColors.emerald;
    final modeText = timerState.mode == FocusMode.study
        ? l10n.focusMode
        : l10n.breakMode;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.focusTimer),
        actions: [
          IconButton(
            tooltip: l10n.configureDurations,
            icon: const Icon(Icons.tune_rounded),
            onPressed: () => _showDurationSettings(context, ref, timerState),
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
          children: [
            Center(
              child: SegmentedButton<FocusMode>(
                segments: [
                  ButtonSegment(
                    value: FocusMode.study,
                    label: Text(l10n.focusTabLabel(timerState.studyMinutes)),
                    icon: const Icon(Icons.psychology_rounded, size: 18),
                  ),
                  ButtonSegment(
                    value: FocusMode.shortBreak,
                    label: Text(l10n.breakTabLabel(timerState.breakMinutes)),
                    icon: const Icon(Icons.coffee_rounded, size: 18),
                  ),
                ],
                selected: {timerState.mode},
                onSelectionChanged: (sel) => notifier.switchMode(sel.first),
              ),
            ),
            const SizedBox(height: 24),

            _clock(context, timerState, accent, modeText),

            const SizedBox(height: 24),

            _controls(context, timerState, notifier),

            const SizedBox(height: 20),

            _courseSelector(context, timerState, courses, notifier),

            const SizedBox(height: 22),

            SectionHeader(
              title: l10n.completedSessions(timerState.history.length),
            ),
            const SizedBox(height: 8),
            if (timerState.history.isEmpty)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Text(l10n.noFocusSessions),
                ),
              )
            else
              ...timerState.history.map((session) {
                final course = session.courseId != null
                    ? courseById[session.courseId]
                    : null;
                final isStudy = session.mode == FocusMode.study;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Card(
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundColor:
                            (isStudy ? AppColors.indigo : AppColors.emerald)
                                .withValues(alpha: 0.16),
                        child: Icon(
                          isStudy
                              ? Icons.psychology_rounded
                              : Icons.coffee_rounded,
                          color: isStudy ? AppColors.indigo : AppColors.emerald,
                          size: 20,
                        ),
                      ),
                      title: Row(
                        children: [
                          Expanded(
                            child: Text(
                              '${isStudy ? l10n.focusMode : l10n.breakMode} • ${l10n.minSuffix(session.durationMinutes)}',
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          if (session.isSample) const SampleBadge(),
                        ],
                      ),
                      subtitle: Text(
                        '${course?.name ?? l10n.generalStudy} • ${DateTimeUtils.formatDate(session.completedAt, isArabic: isAr)}',
                      ),
                      trailing: IconButton(
                        tooltip: l10n.delete,
                        icon: const Icon(Icons.delete_outline, size: 20),
                        onPressed: () => notifier.deleteSession(session.id),
                      ),
                    ),
                  ),
                );
              }),
          ],
        ),
      ),
    );
  }

  Widget _clock(
    BuildContext context,
    FocusTimerState timerState,
    Color accent,
    String modeText,
  ) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    return Center(
      child: SizedBox(
        width: 230,
        height: 230,
        child: Stack(
          fit: StackFit.expand,
          children: [
            CircularProgressIndicator(
              value: timerState.progress,
              strokeWidth: 12,
              backgroundColor: accent.withValues(alpha: 0.16),
              valueColor: AlwaysStoppedAnimation<Color>(accent),
              strokeCap: StrokeCap.round,
            ),
            Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Directionality(
                    textDirection: TextDirection.ltr,
                    child: Text(
                      DateTimeUtils.formatTimerSeconds(
                        timerState.remainingSeconds,
                      ),
                      key: const Key('focus_timer_display'),
                      style: theme.textTheme.displayMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    timerState.isRunning
                        ? l10n.inProgress(modeText)
                        : l10n.readyFor(modeText),
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _controls(
    BuildContext context,
    FocusTimerState timerState,
    FocusTimerNotifier notifier,
  ) {
    final l10n = context.l10n;
    return Wrap(
      alignment: WrapAlignment.center,
      runSpacing: 8,
      spacing: 12,
      children: [
        FilledButton.icon(
          key: const Key('focus_start_pause_button'),
          onPressed: timerState.isRunning ? notifier.pause : notifier.start,
          icon: Icon(
            timerState.isRunning
                ? Icons.pause_rounded
                : Icons.play_arrow_rounded,
          ),
          label: Text(
            timerState.isRunning
                ? l10n.pause
                : (timerState.remainingSeconds < timerState.totalModeSeconds
                      ? l10n.resume
                      : l10n.start),
          ),
        ),
        OutlinedButton.icon(
          key: const Key('focus_reset_button'),
          onPressed: notifier.reset,
          icon: const Icon(Icons.replay_rounded),
          label: Text(l10n.reset),
        ),
      ],
    );
  }

  Widget _courseSelector(
    BuildContext context,
    FocusTimerState timerState,
    List<Course> courses,
    FocusTimerNotifier notifier,
  ) {
    final l10n = context.l10n;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: DropdownButtonFormField<String?>(
          initialValue: courses.any((c) => c.id == timerState.selectedCourseId)
              ? timerState.selectedCourseId
              : null,
          isExpanded: true,
          decoration: InputDecoration(
            labelText: l10n.focusSubjectOptional,
            prefixIcon: const Icon(Icons.menu_book_outlined),
          ),
          items: [
            DropdownMenuItem<String?>(
              value: null,
              child: Text(l10n.generalStudy),
            ),
            ...courses.map(
              (c) => DropdownMenuItem<String?>(
                value: c.id,
                child: Text(
                  c.code.isEmpty ? c.name : '${c.code} — ${c.name}',
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
          ],
          onChanged: notifier.selectCourse,
        ),
      ),
    );
  }

  Future<void> _showDurationSettings(
    BuildContext context,
    WidgetRef ref,
    FocusTimerState state,
  ) async {
    final formKey = GlobalKey<FormState>();
    var studyInput = '${state.studyMinutes}';
    var breakInput = '${state.breakMinutes}';

    await showDialog<void>(
      context: context,
      builder: (ctx) {
        final l10n = ctx.l10n;
        return AlertDialog(
          scrollable: true,
          title: Text(l10n.timerDurations),
          content: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  initialValue: studyInput,
                  onChanged: (value) => studyInput = value,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(labelText: l10n.focusDurationMin),
                  validator: (v) => Validators.positiveInt(
                    v,
                    fieldName: l10n.focusDurationMin,
                    min: 1,
                    max: 180,
                    l10n: l10n,
                  ),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  initialValue: breakInput,
                  onChanged: (value) => breakInput = value,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(labelText: l10n.breakDurationMin),
                  validator: (v) => Validators.positiveInt(
                    v,
                    fieldName: l10n.breakDurationMin,
                    min: 1,
                    max: 60,
                    l10n: l10n,
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: Text(l10n.cancel),
            ),
            FilledButton(
              onPressed: () async {
                if (!formKey.currentState!.validate()) return;
                await ref
                    .read(focusProvider.notifier)
                    .updateDurations(
                      studyMinutes: int.parse(studyInput.trim()),
                      breakMinutes: int.parse(breakInput.trim()),
                    );
                if (ctx.mounted) Navigator.of(ctx).pop();
              },
              child: Text(l10n.save),
            ),
          ],
        );
      },
    );
  }
}
