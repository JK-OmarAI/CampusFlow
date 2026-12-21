import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/l10n/app_localizations.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/date_time_utils.dart';
import '../../core/utils/validators.dart';
import '../../core/widgets/confirm_dialog.dart';
import '../../core/widgets/empty_state.dart';
import '../../core/widgets/sample_badge.dart';
import '../../models/course.dart';
import '../../models/task_item.dart';
import '../../providers/courses_provider.dart';
import '../../providers/tasks_provider.dart';

enum _TaskFilter { all, pending, completed, overdue }

enum _TaskSort { dueDate, priority, title }

class TasksScreen extends ConsumerStatefulWidget {
  const TasksScreen({super.key});

  @override
  ConsumerState<TasksScreen> createState() => _TasksScreenState();
}

class _TasksScreenState extends ConsumerState<TasksScreen> {
  final _searchController = TextEditingController();
  String _searchQuery = '';
  _TaskFilter _filter = _TaskFilter.all;
  _TaskSort _sort = _TaskSort.dueDate;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tasks = ref.watch(tasksProvider);
    final courses = ref.watch(coursesProvider);
    final now = DateTime.now();

    final l10n = context.l10n;

    final courseById = <String, Course>{for (final c in courses) c.id: c};

    final filtered = tasks.where((t) {
      if (_searchQuery.isNotEmpty) {
        final q = _searchQuery.toLowerCase();
        final courseName =
            (t.courseId != null ? courseById[t.courseId]?.name : null) ?? '';
        final matches =
            t.title.toLowerCase().contains(q) ||
            t.description.toLowerCase().contains(q) ||
            courseName.toLowerCase().contains(q);
        if (!matches) return false;
      }

      switch (_filter) {
        case _TaskFilter.all:
          return true;
        case _TaskFilter.pending:
          return !t.isCompleted;
        case _TaskFilter.completed:
          return t.isCompleted;
        case _TaskFilter.overdue:
          return t.isOverdueAt(now);
      }
    }).toList();

    filtered.sort((a, b) {
      switch (_sort) {
        case _TaskSort.dueDate:
          if (a.isCompleted != b.isCompleted) {
            return a.isCompleted ? 1 : -1;
          }
          return a.dueDate.compareTo(b.dueDate);
        case _TaskSort.priority:
          final cmp = b.priority.weight.compareTo(a.priority.weight);
          return cmp != 0 ? cmp : a.dueDate.compareTo(b.dueDate);
        case _TaskSort.title:
          return a.title.toLowerCase().compareTo(b.title.toLowerCase());
      }
    });

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.assignmentsAndTasks),
        actions: [
          PopupMenuButton<_TaskSort>(
            tooltip: l10n.sortTasks,
            icon: const Icon(Icons.sort_rounded),
            initialValue: _sort,
            onSelected: (val) => setState(() => _sort = val),
            itemBuilder: (context) => [
              PopupMenuItem(
                value: _TaskSort.dueDate,
                child: Text(l10n.sortByDueDate),
              ),
              PopupMenuItem(
                value: _TaskSort.priority,
                child: Text(l10n.sortByPriority),
              ),
              PopupMenuItem(
                value: _TaskSort.title,
                child: Text(l10n.sortByTitle),
              ),
            ],
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'tasks_screen',
        key: const Key('add_task_fab'),
        onPressed: () => _showTaskEditor(context, courses),
        icon: const Icon(Icons.add_rounded),
        label: Text(l10n.newTask),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
              child: TextField(
                controller: _searchController,
                decoration: InputDecoration(
                  hintText: l10n.searchTasksHint,
                  prefixIcon: const Icon(Icons.search_rounded),
                  suffixIcon: _searchQuery.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear_rounded),
                          onPressed: () {
                            _searchController.clear();
                            setState(() => _searchQuery = '');
                          },
                        )
                      : null,
                ),
                onChanged: (val) => setState(() => _searchQuery = val.trim()),
              ),
            ),
            SizedBox(
              height: 46,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                children: [
                  _buildFilterChip(l10n.filterAll, _TaskFilter.all),
                  const SizedBox(width: 8),
                  _buildFilterChip(l10n.filterPending, _TaskFilter.pending),
                  const SizedBox(width: 8),
                  _buildFilterChip(l10n.filterOverdue, _TaskFilter.overdue),
                  const SizedBox(width: 8),
                  _buildFilterChip(l10n.filterCompleted, _TaskFilter.completed),
                ],
              ),
            ),
            const SizedBox(height: 6),
            Expanded(
              child: filtered.isEmpty
                  ? EmptyState(
                      icon: Icons.task_alt_rounded,
                      title: tasks.isEmpty
                          ? l10n.noTasksYet
                          : l10n.noMatchingTasks,
                      message: tasks.isEmpty
                          ? l10n.noTasksMessage
                          : l10n.noMatchingTasksMsg,
                      actionLabel: tasks.isEmpty ? l10n.addFirstTask : null,
                      onAction: tasks.isEmpty
                          ? () => _showTaskEditor(context, courses)
                          : null,
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(16, 6, 16, 96),
                      itemCount: filtered.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 10),
                      itemBuilder: (context, index) {
                        final task = filtered[index];
                        return _taskCard(
                          context,
                          now,
                          courseById,
                          courses,
                          task,
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _taskTags(
    BuildContext context,
    TaskItem task,
    Course? course,
    bool isOverdue,
  ) {
    final l10n = context.l10n;
    final isAr = l10n.isArabic;
    return Wrap(
      spacing: 6,
      runSpacing: 6,
      children: [
        _TagPill(
          key: const Key('task_course'),
          label: course?.code.isNotEmpty == true
              ? course!.code
              : (course?.name ?? l10n.general),
          color: course != null ? Color(course.colorValue) : AppColors.indigo,
        ),
        _TagPill(
          label: l10n.priorityBadge(task.priority.name),
          color: _priorityColor(task.priority),
        ),
        _TagPill(
          icon: isOverdue ? Icons.error_outline_rounded : null,
          label: task.isCompleted
              ? l10n.completed
              : isOverdue
              ? l10n.overdueShort(
                  DateTimeUtils.formatShortDate(task.dueDate, isArabic: isAr),
                )
              : l10n.dueShort(
                  DateTimeUtils.formatShortDate(task.dueDate, isArabic: isAr),
                ),
          color: task.isCompleted
              ? AppColors.emerald
              : isOverdue
              ? AppColors.rose
              : AppColors.sky,
        ),
      ],
    );
  }

  Widget _taskCard(
    BuildContext context,
    DateTime now,
    Map<String, Course> courseById,
    List<Course> courses,
    TaskItem task,
  ) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final course = task.courseId != null ? courseById[task.courseId] : null;
    final isOverdue = task.isOverdueAt(now);
    final isUrgent = !task.isCompleted && task.priority == TaskPriority.high;

    return Card(
      shape: isOverdue
          ? RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18),
              side: BorderSide(
                color: AppColors.rose.withValues(alpha: 0.75),
                width: 1.4,
              ),
            )
          : isUrgent
          ? RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18),
              side: BorderSide(
                color: AppColors.amber.withValues(alpha: 0.55),
                width: 1.1,
              ),
            )
          : null,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Checkbox(
              value: task.isCompleted,
              onChanged: (_) async {
                final wasCompleted = task.isCompleted;
                final ok = await ref
                    .read(tasksProvider.notifier)
                    .toggleComplete(task.id);
                if (ok && !wasCompleted && context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      duration: const Duration(seconds: 2),
                      content: Text(l10n.taskCompletedToast),
                    ),
                  );
                }
              },
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            task.title,
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w700,
                              decoration: task.isCompleted
                                  ? TextDecoration.lineThrough
                                  : null,
                              color: task.isCompleted
                                  ? theme.colorScheme.onSurfaceVariant
                                  : null,
                            ),
                          ),
                        ),
                        if (task.isSample) const SampleBadge(),
                      ],
                    ),
                    if (task.description.isNotEmpty) ...[
                      const SizedBox(height: 3),
                      Text(
                        task.description,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                    const SizedBox(height: 8),
                    _taskTags(context, task, course, isOverdue),
                  ],
                ),
              ),
            ),
            PopupMenuButton<String>(
              onSelected: (value) async {
                if (value == 'edit') {
                  _showTaskEditor(context, courses, existing: task);
                } else if (value == 'delete') {
                  final ok = await showConfirmDialog(
                    context: context,
                    title: l10n.deleteTaskTitle,
                    message: l10n.deleteTaskMessage(task.title),
                  );
                  if (ok) {
                    await ref.read(tasksProvider.notifier).deleteTask(task.id);
                  }
                }
              },
              itemBuilder: (context) => [
                PopupMenuItem(value: 'edit', child: Text(l10n.edit)),
                PopupMenuItem(value: 'delete', child: Text(l10n.delete)),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterChip(String label, _TaskFilter value) {
    return FilterChip(
      label: Text(label),
      selected: _filter == value,
      onSelected: (_) => setState(() => _filter = value),
    );
  }

  Color _priorityColor(TaskPriority priority) {
    switch (priority) {
      case TaskPriority.high:
        return AppColors.rose;
      case TaskPriority.medium:
        return AppColors.amber;
      case TaskPriority.low:
        return AppColors.emerald;
    }
  }

  Future<void> _showTaskEditor(
    BuildContext context,
    List<Course> courses, {
    TaskItem? existing,
  }) async {
    final formKey = GlobalKey<FormState>();
    var titleInput = existing?.title ?? '';
    var descInput = existing?.description ?? '';
    String? selectedCourseId = existing?.courseId;
    if (selectedCourseId != null &&
        !courses.any((c) => c.id == selectedCourseId)) {
      selectedCourseId = null;
    }
    var selectedPriority = existing?.priority ?? TaskPriority.medium;
    var dueDate =
        existing?.dueDate ?? DateTime.now().add(const Duration(days: 2));

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (ctx) {
        final l10n = ctx.l10n;
        final isAr = l10n.isArabic;
        return StatefulBuilder(
          builder: (ctx, setSheetState) {
            final bottomInset = MediaQuery.viewInsetsOf(ctx).bottom;
            return SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(20, 20, 20, 24 + bottomInset),
              child: Form(
                key: formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      existing == null ? l10n.newAssignmentTask : l10n.editTask,
                      style: Theme.of(ctx).textTheme.titleLarge
                          ?.copyWith(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      key: const Key('task_title_field'),
                      initialValue: titleInput,
                      onChanged: (value) => titleInput = value,
                      textCapitalization: TextCapitalization.sentences,
                      decoration: InputDecoration(
                        labelText: l10n.taskTitleRequired,
                      ),
                      validator: (v) => Validators.requiredText(
                        v,
                        fieldName: l10n.taskTitle,
                        l10n: l10n,
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      initialValue: descInput,
                      onChanged: (value) => descInput = value,
                      maxLines: 2,
                      decoration: InputDecoration(
                        labelText: l10n.notesOptional,
                      ),
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String?>(
                      initialValue: selectedCourseId,
                      isExpanded: true,
                      decoration: InputDecoration(labelText: l10n.courseLabel),
                      items: [
                        DropdownMenuItem<String?>(
                          value: null,
                          child: Text(l10n.generalNoCourse),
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
                      onChanged: (val) =>
                          setSheetState(() => selectedCourseId = val),
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<TaskPriority>(
                      initialValue: selectedPriority,
                      isExpanded: true,
                      decoration: InputDecoration(labelText: l10n.priority),
                      items: TaskPriority.values
                          .map(
                            (p) => DropdownMenuItem(
                              value: p,
                              child: Text(l10n.priorityLabel(p.name)),
                            ),
                          )
                          .toList(),
                      onChanged: (val) {
                        if (val != null) {
                          setSheetState(() => selectedPriority = val);
                        }
                      },
                    ),
                    const SizedBox(height: 12),
                    OutlinedButton.icon(
                      onPressed: () async {
                        final picked = await showDatePicker(
                          context: ctx,
                          initialDate: dueDate,
                          firstDate: DateTime(2020),
                          lastDate: DateTime(2035),
                        );
                        if (picked != null) {
                          setSheetState(() => dueDate = picked);
                        }
                      },
                      icon: const Icon(Icons.calendar_today_rounded, size: 18),
                      label: Text(
                        l10n.dueDateButton(
                          DateTimeUtils.formatDate(dueDate, isArabic: isAr),
                        ),
                      ),
                    ),
                    const SizedBox(height: 18),
                    FilledButton(
                      key: const Key('task_save_button'),
                      onPressed: () async {
                        if (!formKey.currentState!.validate()) return;
                        final notifier = ref.read(tasksProvider.notifier);
                        if (existing == null) {
                          await notifier.addTask(
                            title: titleInput,
                            description: descInput,
                            courseId: selectedCourseId,
                            dueDate: dueDate,
                            priority: selectedPriority,
                          );
                        } else {
                          await notifier.updateTask(
                            existing.copyWith(
                              title: titleInput.trim(),
                              description: descInput.trim(),
                              courseId: selectedCourseId,
                              clearCourse: selectedCourseId == null,
                              dueDate: dueDate,
                              priority: selectedPriority,
                            ),
                          );
                        }
                        if (ctx.mounted) Navigator.of(ctx).pop();
                      },
                      child: Text(
                        existing == null ? l10n.saveTask : l10n.updateTask,
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}

class _TagPill extends StatelessWidget {
  final String label;
  final Color color;
  final IconData? icon;

  const _TagPill({
    super.key,
    required this.label,
    required this.color,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 12, color: color),
            const SizedBox(width: 4),
          ],
          Flexible(
            child: Text(
              label,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: color,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
