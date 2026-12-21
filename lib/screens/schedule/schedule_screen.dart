import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/l10n/app_localizations.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/date_time_utils.dart';
import '../../core/widgets/confirm_dialog.dart';
import '../../core/widgets/empty_state.dart';
import '../../core/widgets/sample_badge.dart';
import '../../models/course.dart';
import '../../models/schedule_entry.dart';
import '../../providers/courses_provider.dart';
import '../../providers/schedule_provider.dart';

class ScheduleScreen extends ConsumerStatefulWidget {
  const ScheduleScreen({super.key});

  @override
  ConsumerState<ScheduleScreen> createState() => _ScheduleScreenState();
}

class _ScheduleScreenState extends ConsumerState<ScheduleScreen> {
  bool _isWeeklyView = false;
  int _selectedDay = DateTime.now().weekday;

  @override
  Widget build(BuildContext context) {
    final entries = ref.watch(scheduleProvider);
    final courses = ref.watch(coursesProvider);
    final conflictIds = ref.read(scheduleProvider.notifier).conflictingEntryIds;
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final isAr = l10n.isArabic;

    final courseById = <String, Course>{for (final c in courses) c.id: c};
    final dayEntries = entries
        .where((e) => e.dayOfWeek == _selectedDay)
        .toList();

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.weeklySchedule),
        actions: [
          Padding(
            padding: const EdgeInsetsDirectional.only(end: 12),
            child: SegmentedButton<bool>(
              showSelectedIcon: false,
              segments: [
                ButtonSegment(value: false, label: Text(l10n.daily)),
                ButtonSegment(value: true, label: Text(l10n.weekly)),
              ],
              selected: {_isWeeklyView},
              onSelectionChanged: (sel) {
                setState(() => _isWeeklyView = sel.first);
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'schedule_screen',
        onPressed: () {
          if (courses.isEmpty) {
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(SnackBar(content: Text(l10n.needCourseForSchedule)));
            return;
          }
          _showScheduleEditor(context, courses);
        },
        icon: const Icon(Icons.add_rounded),
        label: Text(l10n.addSession),
      ),
      body: SafeArea(
        child: Column(
          children: [
            if (conflictIds.isNotEmpty) _conflictBanner(context, conflictIds),

            if (!_isWeeklyView) ...[
              _daySelector(context, entries),

              Expanded(
                child: dayEntries.isEmpty
                    ? EmptyState(
                        icon: Icons.event_note_rounded,
                        title: l10n.noClassesOnDay(
                          DateTimeUtils.weekdayName(
                            _selectedDay,
                            isArabic: isAr,
                          ),
                        ),
                        message: l10n.tapAddSession,
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
                        itemCount: dayEntries.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 10),
                        itemBuilder: (context, idx) {
                          final entry = dayEntries[idx];
                          return _ScheduleCard(
                            key: ValueKey(entry.id),
                            entry: entry,
                            course: courseById[entry.courseId],
                            hasConflict: conflictIds.contains(entry.id),
                            onEdit: () => _showScheduleEditor(
                              context,
                              courses,
                              existing: entry,
                            ),
                            onDelete: () => _confirmDelete(context, entry),
                          );
                        },
                      ),
              ),
            ] else
              Expanded(
                child: entries.isEmpty
                    ? EmptyState(
                        icon: Icons.calendar_month_rounded,
                        title: l10n.emptyScheduleTitle,
                        message: l10n.emptyScheduleMsg,
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
                        itemCount: 7,
                        itemBuilder: (context, index) {
                          final day = index + 1;
                          final items = entries
                              .where((e) => e.dayOfWeek == day)
                              .toList();
                          if (items.isEmpty) return const SizedBox.shrink();
                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Padding(
                                padding: const EdgeInsets.only(
                                  top: 10,
                                  bottom: 8,
                                ),
                                child: Text(
                                  DateTimeUtils.weekdayName(
                                    day,
                                    isArabic: isAr,
                                  ),
                                  style: theme.textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                              ...items.map(
                                (entry) => Padding(
                                  padding: const EdgeInsets.only(bottom: 10),
                                  child: _ScheduleCard(
                                    entry: entry,
                                    course: courseById[entry.courseId],
                                    hasConflict: conflictIds.contains(entry.id),
                                    onEdit: () => _showScheduleEditor(
                                      context,
                                      courses,
                                      existing: entry,
                                    ),
                                    onDelete: () =>
                                        _confirmDelete(context, entry),
                                  ),
                                ),
                              ),
                            ],
                          );
                        },
                      ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _conflictBanner(BuildContext context, Set<String> conflictIds) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.fromLTRB(16, 8, 16, 4),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.amber.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.amber.withValues(alpha: 0.5)),
      ),
      child: Row(
        children: [
          const Icon(Icons.warning_amber_rounded, color: AppColors.amber),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              l10n.conflictBanner(conflictIds.length),
              style: theme.textTheme.bodySmall?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _daySelector(BuildContext context, List<ScheduleEntry> entries) {
    final l10n = context.l10n;
    final isAr = l10n.isArabic;
    return SizedBox(
      height: 54,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        itemCount: 7,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final day = index + 1;
          final selected = day == _selectedDay;
          final count = entries.where((e) => e.dayOfWeek == day).length;
          return ChoiceChip(
            label: Text(
              '${DateTimeUtils.weekdayAbbr(day, isArabic: isAr)}${count > 0 ? ' ($count)' : ''}',
            ),
            selected: selected,
            onSelected: (_) => setState(() => _selectedDay = day),
          );
        },
      ),
    );
  }

  Future<void> _confirmDelete(BuildContext context, ScheduleEntry entry) async {
    final l10n = context.l10n;
    final isAr = l10n.isArabic;
    final ok = await showConfirmDialog(
      context: context,
      title: l10n.deleteSessionTitle,
      message:
          '${DateTimeUtils.weekdayName(entry.dayOfWeek, isArabic: isAr)} (${DateTimeUtils.formatMinutes(entry.startMinutes, isArabic: isAr)} – ${DateTimeUtils.formatMinutes(entry.endMinutes, isArabic: isAr)})',
    );
    if (ok) {
      await ref.read(scheduleProvider.notifier).deleteEntry(entry.id);
    }
  }

  Future<void> _showScheduleEditor(
    BuildContext context,
    List<Course> courses, {
    ScheduleEntry? existing,
  }) async {
    String selectedCourseId = existing?.courseId ?? courses.first.id;
    if (!courses.any((c) => c.id == selectedCourseId)) {
      selectedCourseId = courses.first.id;
    }
    int dayOfWeek = existing?.dayOfWeek ?? _selectedDay;
    TimeOfDay startTime = existing != null
        ? TimeOfDay(
            hour: existing.startMinutes ~/ 60,
            minute: existing.startMinutes % 60,
          )
        : const TimeOfDay(hour: 9, minute: 0);
    TimeOfDay endTime = existing != null
        ? TimeOfDay(
            hour: existing.endMinutes ~/ 60,
            minute: existing.endMinutes % 60,
          )
        : const TimeOfDay(hour: 10, minute: 30);

    final initialCourse = courses.firstWhere((c) => c.id == selectedCourseId);
    var locationInput = existing?.location ?? initialCourse.location;
    var noteInput = existing?.note ?? '';
    String? validationError;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (ctx) {
        final l10n = ctx.l10n;
        final isAr = l10n.isArabic;
        return StatefulBuilder(
          builder: (ctx, setSheetState) {
            final startMin = startTime.hour * 60 + startTime.minute;
            final endMin = endTime.hour * 60 + endTime.minute;
            final candidate = ScheduleEntry(
              id: existing?.id ?? '__new__',
              courseId: selectedCourseId,
              dayOfWeek: dayOfWeek,
              startMinutes: startMin,
              endMinutes: endMin,
              location: locationInput,
            );
            final overlaps = endMin > startMin
                ? ref.read(scheduleProvider.notifier).findOverlaps(candidate)
                : <ScheduleEntry>[];

            final bottomInset = MediaQuery.viewInsetsOf(ctx).bottom;
            return SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(20, 20, 20, 24 + bottomInset),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    existing == null
                        ? l10n.addScheduleSession
                        : l10n.editSession,
                    style: Theme.of(ctx).textTheme.titleLarge
                        ?.copyWith(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 16),
                  DropdownButtonFormField<String>(
                    initialValue: selectedCourseId,
                    isExpanded: true,
                    decoration: InputDecoration(labelText: l10n.courseLabel),
                    items: courses
                        .map(
                          (c) => DropdownMenuItem(
                            value: c.id,
                            child: Text(
                              c.code.isEmpty ? c.name : '${c.code} — ${c.name}',
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        )
                        .toList(),
                    onChanged: (val) {
                      if (val == null) return;
                      setSheetState(() {
                        selectedCourseId = val;
                        if (existing == null) {
                          final c = courses.firstWhere((e) => e.id == val);
                          locationInput = c.location;
                        }
                      });
                    },
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<int>(
                    initialValue: dayOfWeek,
                    isExpanded: true,
                    decoration: InputDecoration(labelText: l10n.dayOfWeek),
                    items: List.generate(
                      7,
                      (i) => DropdownMenuItem(
                        value: i + 1,
                        child: Text(
                          DateTimeUtils.weekdayName(i + 1, isArabic: isAr),
                        ),
                      ),
                    ),
                    onChanged: (val) {
                      if (val != null) setSheetState(() => dayOfWeek = val);
                    },
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () async {
                            final picked = await showTimePicker(
                              context: ctx,
                              initialTime: startTime,
                            );
                            if (picked != null) {
                              setSheetState(() {
                                startTime = picked;
                                validationError = null;
                              });
                            }
                          },
                          icon: const Icon(Icons.schedule_rounded, size: 18),
                          label: Text(
                            l10n.startLabel(
                              DateTimeUtils.formatMinutes(
                                startMin,
                                isArabic: isAr,
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () async {
                            final picked = await showTimePicker(
                              context: ctx,
                              initialTime: endTime,
                            );
                            if (picked != null) {
                              setSheetState(() {
                                endTime = picked;
                                validationError = null;
                              });
                            }
                          },
                          icon: const Icon(Icons.schedule_rounded, size: 18),
                          label: Text(
                            l10n.endLabel(
                              DateTimeUtils.formatMinutes(
                                endMin,
                                isArabic: isAr,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  if (overlaps.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: AppColors.amber.withValues(alpha: 0.16),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: AppColors.amber.withValues(alpha: 0.5),
                        ),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.warning_amber_rounded,
                            color: AppColors.amber,
                            size: 18,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              l10n.overlapWarning(
                                overlaps.length,
                                DateTimeUtils.weekdayName(
                                  dayOfWeek,
                                  isArabic: isAr,
                                ),
                              ),
                              style: Theme.of(ctx).textTheme.bodySmall,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                  const SizedBox(height: 12),
                  TextFormField(
                    key: ValueKey(selectedCourseId),
                    initialValue: locationInput,
                    onChanged: (value) => locationInput = value,
                    decoration: InputDecoration(labelText: l10n.locationRoom),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    initialValue: noteInput,
                    onChanged: (value) => noteInput = value,
                    decoration: InputDecoration(labelText: l10n.noteOptional),
                  ),
                  if (validationError != null) ...[
                    const SizedBox(height: 10),
                    Text(
                      validationError!,
                      style: TextStyle(color: Theme.of(ctx).colorScheme.error),
                    ),
                  ],
                  const SizedBox(height: 18),
                  FilledButton(
                    onPressed: () async {
                      if (endMin <= startMin) {
                        setSheetState(() {
                          validationError = l10n.errEndAfterStart;
                        });
                        return;
                      }
                      final notifier = ref.read(scheduleProvider.notifier);
                      if (existing == null) {
                        await notifier.addEntry(
                          courseId: selectedCourseId,
                          dayOfWeek: dayOfWeek,
                          startMinutes: startMin,
                          endMinutes: endMin,
                          location: locationInput,
                          note: noteInput,
                        );
                      } else {
                        await notifier.updateEntry(
                          existing.copyWith(
                            courseId: selectedCourseId,
                            dayOfWeek: dayOfWeek,
                            startMinutes: startMin,
                            endMinutes: endMin,
                            location: locationInput.trim(),
                            note: noteInput.trim(),
                          ),
                        );
                      }
                      if (ctx.mounted) Navigator.of(ctx).pop();
                    },
                    child: Text(
                      existing == null ? l10n.saveSession : l10n.updateSession,
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}

class _ScheduleCard extends StatelessWidget {
  final ScheduleEntry entry;
  final Course? course;
  final bool hasConflict;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _ScheduleCard({
    super.key,
    required this.entry,
    required this.course,
    required this.hasConflict,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final isAr = l10n.isArabic;
    final accent = Color(course?.colorValue ?? AppColors.indigo.toARGB32());
    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(
          color: hasConflict
              ? AppColors.amber
              : theme.dividerColor.withValues(alpha: 0.4),
          width: hasConflict ? 1.5 : 1,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            Container(
              width: 6,
              height: 54,
              decoration: BoxDecoration(
                color: accent,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          course?.name ?? l10n.courseLabel,
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      if (hasConflict)
                        Container(
                          margin: const EdgeInsetsDirectional.only(end: 6),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.amber.withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            l10n.conflictBadge,
                            style: const TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              color: AppColors.amber,
                            ),
                          ),
                        ),
                      if (entry.isSample) const SampleBadge(),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${DateTimeUtils.formatMinutes(entry.startMinutes, isArabic: isAr)} – ${DateTimeUtils.formatMinutes(entry.endMinutes, isArabic: isAr)}',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: accent,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  if (entry.location.isNotEmpty || entry.note.isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Text(
                      [
                        if (entry.location.isNotEmpty) entry.location,
                        if (entry.note.isNotEmpty) entry.note,
                      ].join(' • '),
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            IconButton(
              tooltip: l10n.editSession,
              icon: const Icon(Icons.edit_outlined, size: 20),
              onPressed: onEdit,
            ),
            IconButton(
              tooltip: l10n.delete,
              icon: const Icon(Icons.delete_outline, size: 20),
              onPressed: onDelete,
            ),
          ],
        ),
      ),
    );
  }
}
