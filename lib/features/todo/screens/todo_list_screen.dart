import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fluentui_system_icons/fluentui_system_icons.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_colors_extension.dart';
import '../../../core/widgets/app_ui.dart';
import '../models/todo_item.dart';
import '../providers/todo_provider.dart';
import '../widgets/new_task_sheet.dart';
import '../widgets/todo_ui.dart';

enum _Tab { today, upcoming, all, done }

class TodoListScreen extends ConsumerStatefulWidget {
  const TodoListScreen({super.key});

  @override
  ConsumerState<TodoListScreen> createState() => _TodoListScreenState();
}

class _TodoListScreenState extends ConsumerState<TodoListScreen> {
  _Tab _tab = _Tab.today;
  bool _searching = false;
  String _query = '';
  final _search = TextEditingController();

  /// Rows swiped away; kept out of the list until the stream catches up.
  final Set<String> _dismissed = {};

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  bool _matches(TodoItem t, String q) =>
      t.title.toLowerCase().contains(q) || (t.notes ?? '').toLowerCase().contains(q) || t.children.any((c) => _matches(c, q));

  static DateTime _today() {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day);
  }

  /// Which group an open task belongs in.
  static String _bucket(TodoItem t) {
    final due = t.dueDay;
    if (due == null) return 'No date';
    final diff = due.difference(_today()).inDays;
    if (diff < 0) return 'Overdue';
    if (diff == 0) return 'Today';
    if (diff == 1) return 'Tomorrow';
    return 'Later';
  }

  static int _byPriority(TodoItem a, TodoItem b) {
    final p = TodoPriority.rank(b.priority).compareTo(TodoPriority.rank(a.priority));
    if (p != 0) return p;
    final ad = a.dueDate, bd = b.dueDate;
    if (ad != null && bd != null && ad != bd) return ad.compareTo(bd);
    if (ad == null && bd != null) return 1;
    if (ad != null && bd == null) return -1;
    return a.createdAt.compareTo(b.createdAt);
  }

  static int _byDate(TodoItem a, TodoItem b) {
    final d = a.dueDate!.compareTo(b.dueDate!);
    return d != 0 ? d : _byPriority(a, b);
  }

  List<(String, List<TodoItem>)> _sections(List<TodoItem> tasks) {
    if (_tab == _Tab.done) {
      final done = tasks.where((t) => t.isDone).toList()
        ..sort((a, b) => (b.completedAt ?? b.createdAt).compareTo(a.completedAt ?? a.createdAt));
      return [if (done.isNotEmpty) ('Completed', done)];
    }
    final names = switch (_tab) {
      _Tab.today => const ['Overdue', 'Today'],
      _Tab.upcoming => const ['Tomorrow', 'Later'],
      _ => const ['Overdue', 'Today', 'Tomorrow', 'Later', 'No date'],
    };
    final open = tasks.where((t) => !t.isDone);
    return [
      for (final name in names)
        if (open.any((t) => _bucket(t) == name))
          (
            name,
            open.where((t) => _bucket(t) == name).toList()..sort(name == 'Later' || name == 'Overdue' ? _byDate : _byPriority),
          ),
    ];
  }

  Future<void> _delete(TodoItem task) async {
    final messenger = ScaffoldMessenger.of(context);
    final repo = ref.read(todoRepositoryProvider);
    setState(() => _dismissed.add(task.id));
    final stamp = await repo.delete(task.id);
    showTodoUndo(messenger, 'Task deleted', () async {
      await repo.undoDelete(task.id, stamp);
      if (mounted) setState(() => _dismissed.remove(task.id));
    });
  }

  void _toggleSearch() {
    setState(() {
      _searching = !_searching;
      if (!_searching) {
        _search.clear();
        _query = '';
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    final tasksAsync = ref.watch(todosProvider);

    return Scaffold(
      backgroundColor: c.background,
      appBar: AppBar(
        backgroundColor: c.background,
        centerTitle: false,
        title: _searching
            ? TextField(
                controller: _search,
                autofocus: true,
                onChanged: (v) => setState(() => _query = v),
                decoration: const InputDecoration(
                  hintText: 'Search tasks',
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  filled: false,
                ),
              )
            : const Text('To-do'),
        actions: [
          IconButton(
            tooltip: _searching ? 'Close search' : 'Search tasks',
            icon: Icon(_searching ? FluentIcons.dismiss_24_regular : FluentIcons.search_24_regular),
            onPressed: _toggleSearch,
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => showNewTaskSheet(context),
        icon: const Icon(FluentIcons.add_24_regular),
        label: const Text('New task', style: TextStyle(fontWeight: FontWeight.w800)),
      ),
      body: tasksAsync.when(
        skipLoadingOnReload: true,
        loading: () => const Padding(padding: EdgeInsets.all(20), child: SkeletonList(rows: 5)),
        error: (e, _) => Center(
          child: AppEmptyState(
            icon: FluentIcons.error_circle_24_regular,
            title: 'Could not load your tasks',
            message: '$e',
          ),
        ),
        data: (all) => _buildList(context, all.where((t) => !_dismissed.contains(t.id)).toList()),
      ),
    );
  }

  Widget _buildList(BuildContext context, List<TodoItem> all) {
    final c = context.appColors;
    final attention = ref.watch(todoAttentionProvider);
    final q = _query.trim().toLowerCase();
    final tasks = q.isEmpty ? all : all.where((t) => _matches(t, q)).toList();
    final sections = _sections(tasks);
    final openCount = all.where((t) => !t.isDone).length;

    final summaryStyle = TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: c.textSecondary);
    final summary = attention.overdue == 0 && attention.dueToday == 0
        ? Text(openCount == 0 ? 'All clear' : '$openCount open · nothing due today', style: summaryStyle)
        : Text.rich(TextSpan(style: summaryStyle, children: [
            TextSpan(text: '${attention.dueToday} due today'),
            if (attention.overdue > 0) ...[
              const TextSpan(text: ' · '),
              TextSpan(text: '${attention.overdue} overdue', style: TextStyle(color: c.expense, fontWeight: FontWeight.w700)),
            ],
          ]));

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 110),
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      children: [
        summary,
        const SizedBox(height: 14),
        AppSegmented<_Tab>(
          segments: const [
            AppSegment(_Tab.today, 'Today'),
            AppSegment(_Tab.upcoming, 'Upcoming'),
            AppSegment(_Tab.all, 'All'),
            AppSegment(_Tab.done, 'Done'),
          ],
          selected: _tab,
          onChanged: (t) => setState(() => _tab = t),
        ),
        const SizedBox(height: 10),
        if (sections.isEmpty)
          _empty(q.isNotEmpty)
        else
          for (final (name, items) in sections) ...[
            GroupLabel(name),
            AppListGroup(
              dividerIndent: 56,
              children: [for (final t in items) _row(context, t)],
            ),
            const SizedBox(height: 8),
          ],
      ],
    );
  }

  Widget _empty(bool searching) {
    if (searching) {
      return const AppEmptyState(icon: FluentIcons.search_24_regular, title: 'No matching tasks', message: 'Try a different word.');
    }
    return switch (_tab) {
      _Tab.today => const AppEmptyState(
          icon: FluentIcons.checkmark_circle_24_regular,
          title: 'Nothing due today',
          message: 'Tasks due today, and anything overdue, show up here.',
        ),
      _Tab.upcoming => const AppEmptyState(
          icon: FluentIcons.calendar_ltr_24_regular,
          title: 'Nothing coming up',
          message: 'Give a task a date to see it here.',
        ),
      _Tab.all => const AppEmptyState(
          icon: FluentIcons.task_list_ltr_24_regular,
          title: 'No tasks yet',
          message: 'Tap New task to add your first one.',
        ),
      _Tab.done => const AppEmptyState(
          icon: FluentIcons.checkmark_starburst_24_regular,
          title: 'Nothing finished yet',
          message: 'Tasks you tick off show up here.',
        ),
    };
  }

  Widget _row(BuildContext context, TodoItem task) {
    final c = context.appColors;
    final repo = ref.read(todoRepositoryProvider);
    return Dismissible(
      key: ValueKey(task.id),
      direction: DismissDirection.endToStart,
      background: Container(
        color: c.expense,
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 22),
        child: const Icon(FluentIcons.delete_24_regular, color: Colors.white),
      ),
      onDismissed: (_) => _delete(task),
      child: InkWell(
        onTap: () => context.push('/todo/${task.id}'),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(6, 6, 12, 6),
          child: Row(
            children: [
              TodoCheckbox(
                value: task.isDone,
                label: task.isDone ? 'Mark ${task.title} not done' : 'Complete ${task.title}',
                ringColor: task.priority == TodoPriority.none ? null : todoPriorityColor(context, task.priority),
                onChanged: (v) => repo.setDone(task.id, v),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        task.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: task.isDone ? c.textSecondary : c.textPrimary,
                          decoration: task.isDone ? TextDecoration.lineThrough : null,
                          decorationColor: c.textSecondary,
                        ),
                      ),
                      if (task.priority != TodoPriority.none || task.dueDate != null || task.children.isNotEmpty || task.hasNotes) ...[
                        const SizedBox(height: 4),
                        TodoMetaRow(task: task),
                      ],
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 6),
              Icon(FluentIcons.chevron_right_20_regular, size: 18, color: c.textSecondary),
            ],
          ),
        ),
      ),
    );
  }
}
