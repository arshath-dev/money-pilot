import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fluentui_system_icons/fluentui_system_icons.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../core/theme/app_colors_extension.dart';
import '../../../core/utils/text_utils.dart';
import '../../../core/widgets/app_ui.dart';
import '../models/todo_item.dart';
import '../providers/todo_provider.dart';
import '../widgets/todo_ui.dart';

class TodoDetailsScreen extends ConsumerStatefulWidget {
  final String taskId;
  const TodoDetailsScreen({super.key, required this.taskId});

  @override
  ConsumerState<TodoDetailsScreen> createState() => _TodoDetailsScreenState();
}

class _TodoDetailsScreenState extends ConsumerState<TodoDetailsScreen> {
  late final TodoRepository _repo;
  final _title = TextEditingController();
  final _notes = TextEditingController();
  final _newSubtask = TextEditingController();
  final _newSubtaskFocus = FocusNode();
  final Map<String, TextEditingController> _stepFields = {};
  final Set<String> _expanded = {};
  Timer? _titleTimer;
  Timer? _notesTimer;
  bool _loaded = false;
  bool _leaving = false;

  @override
  void initState() {
    super.initState();
    _repo = ref.read(todoRepositoryProvider);
  }

  @override
  void dispose() {
    // Save anything typed in the last moment before leaving.
    if (_titleTimer?.isActive ?? false) _saveTitle();
    if (_notesTimer?.isActive ?? false) _saveNotes();
    _title.dispose();
    _notes.dispose();
    _newSubtask.dispose();
    _newSubtaskFocus.dispose();
    for (final c in _stepFields.values) {
      c.dispose();
    }
    super.dispose();
  }

  void _saveTitle() {
    _titleTimer?.cancel();
    if (_title.text.trim().isNotEmpty) _repo.updateTask(widget.taskId, title: _title.text);
  }

  void _saveNotes() {
    _notesTimer?.cancel();
    _repo.updateTask(widget.taskId, notes: _notes.text);
  }

  DateTime _day(int offset) {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day + offset);
  }

  Future<void> _pickDate(TodoItem task) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: task.dueDay ?? _day(0),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null) await _repo.updateTask(task.id, dueDate: DateTime(picked.year, picked.month, picked.day));
  }

  Future<void> _deleteTask() async {
    final messenger = ScaffoldMessenger.of(context);
    if (_titleTimer?.isActive ?? false) _saveTitle();
    if (_notesTimer?.isActive ?? false) _saveNotes();
    setState(() => _leaving = true);
    final stamp = await _repo.delete(widget.taskId);
    if (mounted) context.pop();
    showTodoUndo(messenger, 'Task deleted', () => _repo.undoDelete(widget.taskId, stamp));
  }

  Future<void> _deleteChild(TodoItem item, {required bool isStep}) async {
    final messenger = ScaffoldMessenger.of(context);
    final stamp = await _repo.delete(item.id);
    showTodoUndo(messenger, isStep ? 'Step deleted' : 'Subtask deleted', () => _repo.undoDelete(item.id, stamp));
  }

  Future<void> _rename(TodoItem item, {required bool isStep}) async {
    final result = await showDialog<String>(
      context: context,
      builder: (_) => _RenameDialog(title: isStep ? 'Rename step' : 'Rename subtask', initial: item.title),
    );
    if (result != null && tidyText(result) != null) await _repo.updateTask(item.id, title: result);
  }

  void _addSubtask() {
    final text = _newSubtask.text;
    if (text.trim().isEmpty) return;
    _repo.addChild(widget.taskId, text);
    _newSubtask.clear();
    _newSubtaskFocus.requestFocus();
  }

  void _addStep(TodoItem subtask) {
    final field = _stepFields[subtask.id];
    if (field == null || field.text.trim().isEmpty) return;
    _repo.addChild(subtask.id, field.text);
    field.clear();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    final taskAsync = ref.watch(todoByIdProvider(widget.taskId));
    final task = taskAsync.valueOrNull;

    return Scaffold(
      backgroundColor: c.background,
      appBar: AppBar(
        backgroundColor: c.background,
        centerTitle: false,
        title: const Text('Task'),
        actions: [
          if (task != null && !_leaving)
            IconButton(
              tooltip: 'Delete task',
              icon: Icon(FluentIcons.delete_24_regular, color: c.expense),
              onPressed: _deleteTask,
            ),
        ],
      ),
      body: _leaving
          ? const SizedBox.shrink()
          : taskAsync.isLoading && task == null
              ? const Padding(padding: EdgeInsets.all(20), child: SkeletonList(rows: 4))
              : task == null
                  ? const Center(
                      child: AppEmptyState(
                        icon: FluentIcons.task_list_ltr_24_regular,
                        title: 'Task not found',
                        message: 'It may have been deleted.',
                      ),
                    )
                  : _body(context, task),
    );
  }

  Widget _body(BuildContext context, TodoItem task) {
    final c = context.appColors;
    if (!_loaded) {
      _loaded = true;
      _title.text = task.title;
      _notes.text = task.notes ?? '';
    }
    final label = TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: c.textSecondary);
    final quickDays = [('Today', _day(0)), ('Tomorrow', _day(1)), ('Next week', _day(7))];
    final pickedOther = task.dueDay != null && !quickDays.any((d) => d.$2 == task.dueDay);
    final total = task.children.length;
    final done = task.doneChildren;

    Widget chip(String text, bool selected, VoidCallback onTap, {IconData? icon}) => ChoiceChip(
          label: Text(text),
          avatar: icon == null ? null : Icon(icon, size: 16),
          selected: selected,
          showCheckmark: false,
          onSelected: (_) => onTap(),
        );

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 40),
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      children: [
        // Title with its tick box.
        Row(
          children: [
            Transform.translate(
              offset: const Offset(-8, 0),
              child: TodoCheckbox(
                value: task.isDone,
                size: 28,
                label: task.isDone ? 'Mark task not done' : 'Complete task',
                ringColor: task.priority == TodoPriority.none ? null : todoPriorityColor(context, task.priority),
                onChanged: (v) => _repo.setDone(task.id, v),
              ),
            ),
            Expanded(
              child: TextField(
                controller: _title,
                maxLines: null,
                textCapitalization: TextCapitalization.sentences,
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  height: 1.25,
                  color: task.isDone ? c.textSecondary : c.textPrimary,
                  decoration: task.isDone ? TextDecoration.lineThrough : null,
                  decorationColor: c.textSecondary,
                ),
                decoration: const InputDecoration(
                  isCollapsed: true,
                  hintText: 'Task name',
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  filled: false,
                ),
                onChanged: (_) {
                  _titleTimer?.cancel();
                  _titleTimer = Timer(const Duration(milliseconds: 600), _saveTitle);
                },
                onSubmitted: (_) => _saveTitle(),
              ),
            ),
          ],
        ),
        const SizedBox(height: 18),

        Text('Priority', style: label),
        const SizedBox(height: 8),
        AppSegmented<String>(
          segments: [for (final p in TodoPriority.all) AppSegment(p, TodoPriority.labels[p]!)],
          selected: task.priority,
          selectedColor: todoPriorityColor(context, task.priority),
          onChanged: (p) => _repo.updateTask(task.id, priority: p),
        ),
        const SizedBox(height: 20),

        Text('Priority date', style: label),
        const SizedBox(height: 8),
        Wrap(spacing: 8, runSpacing: 8, children: [
          for (final (name, day) in quickDays) chip(name, task.dueDay == day, () => _repo.updateTask(task.id, dueDate: day)),
          chip(pickedOther ? todoDueLabel(task.dueDate!) : 'Pick date', pickedOther, () => _pickDate(task),
              icon: FluentIcons.calendar_ltr_20_regular),
        ]),
        if (task.dueDate != null) ...[
          const SizedBox(height: 6),
          Row(children: [
            Icon(FluentIcons.calendar_ltr_16_regular, size: 16, color: task.isOverdue ? c.expense : c.textSecondary),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                '${task.isOverdue ? 'Overdue · was due' : 'Due'} ${DateFormat('EEEE, d MMM').format(task.dueDate!)}',
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: task.isOverdue ? c.expense : c.textSecondary),
              ),
            ),
            TextButton(
              onPressed: () => _repo.updateTask(task.id, clearDueDate: true),
              child: const Text('Clear'),
            ),
          ]),
        ],
        const SizedBox(height: 20),

        Text('Notes', style: label),
        const SizedBox(height: 8),
        TextField(
          controller: _notes,
          minLines: 3,
          maxLines: 8,
          textCapitalization: TextCapitalization.sentences,
          decoration: const InputDecoration(hintText: 'Add details, links or anything to remember'),
          onChanged: (_) {
            _notesTimer?.cancel();
            _notesTimer = Timer(const Duration(milliseconds: 700), _saveNotes);
          },
        ),
        const SizedBox(height: 22),

        Row(children: [
          Expanded(child: Text('Subtasks', style: label)),
          if (total > 0) Text('$done of $total done', style: label.copyWith(fontWeight: FontWeight.w600)),
        ]),
        if (total > 0) ...[
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: done / total,
              minHeight: 6,
              backgroundColor: c.border,
              color: c.primary,
            ),
          ),
        ],
        const SizedBox(height: 10),
        AppListGroup(
          dividerIndent: 52,
          children: [
            for (final s in task.children) KeyedSubtree(key: ValueKey(s.id), child: _subtaskTile(context, s)),
            _addField(
              key: const ValueKey('add-subtask'),
              controller: _newSubtask,
              focusNode: _newSubtaskFocus,
              hint: 'Add a subtask',
              onSubmit: _addSubtask,
              padding: const EdgeInsets.fromLTRB(14, 4, 8, 4),
            ),
          ],
        ),
        const SizedBox(height: 24),

        if (task.isDone)
          OutlinedButton.icon(
            onPressed: () => _repo.setDone(task.id, false),
            style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(54)),
            icon: const Icon(FluentIcons.arrow_undo_20_regular),
            label: const Text('Mark as not done', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
          )
        else
          FilledButton.icon(
            onPressed: () => _repo.setDone(task.id, true),
            style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(54)),
            icon: const Icon(FluentIcons.checkmark_20_regular),
            label: const Text('Mark task complete', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
          ),
        const SizedBox(height: 12),
        Text(
          [
            'Added ${DateFormat('d MMM yyyy').format(task.createdAt)}',
            if (task.isDone && task.completedAt != null) 'Done ${DateFormat('d MMM yyyy').format(task.completedAt!)}',
          ].join(' · '),
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 12, color: c.textSecondary),
        ),
      ],
    );
  }

  Widget _subtaskTile(BuildContext context, TodoItem s) {
    final c = context.appColors;
    final open = _expanded.contains(s.id);
    final steps = s.children;
    final field = _stepFields.putIfAbsent(s.id, TextEditingController.new);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        InkWell(
          onTap: () => setState(() => open ? _expanded.remove(s.id) : _expanded.add(s.id)),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(4, 2, 0, 2),
            child: Row(children: [
              TodoCheckbox(
                value: s.isDone,
                square: true,
                size: 22,
                label: s.isDone ? 'Mark ${s.title} not done' : 'Complete ${s.title}',
                onChanged: (v) => _repo.setDone(s.id, v),
              ),
              const SizedBox(width: 4),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      s.title,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: s.isDone ? c.textSecondary : c.textPrimary,
                        decoration: s.isDone ? TextDecoration.lineThrough : null,
                        decorationColor: c.textSecondary,
                      ),
                    ),
                    if (steps.isNotEmpty)
                      Text(
                        '${s.doneChildren} of ${steps.length} ${steps.length == 1 ? 'step' : 'steps'}',
                        style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: c.textSecondary),
                      ),
                  ],
                ),
              ),
              AnimatedRotation(
                turns: open ? 0.5 : 0,
                duration: const Duration(milliseconds: 180),
                child: Icon(FluentIcons.chevron_down_20_regular, size: 18, color: c.textSecondary,
                    semanticLabel: open ? 'Hide steps' : 'Show steps'),
              ),
              _menu(context, s, isStep: false),
            ]),
          ),
        ),
        if (open) ...[
          for (final step in steps)
            Padding(
              key: ValueKey(step.id),
              padding: const EdgeInsets.only(left: 36),
              child: Row(children: [
                TodoCheckbox(
                  value: step.isDone,
                  square: true,
                  size: 20,
                  label: step.isDone ? 'Mark ${step.title} not done' : 'Complete ${step.title}',
                  onChanged: (v) => _repo.setDone(step.id, v),
                ),
                const SizedBox(width: 2),
                Expanded(
                  child: Text(
                    step.title,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: step.isDone ? c.textSecondary : c.textPrimary,
                      decoration: step.isDone ? TextDecoration.lineThrough : null,
                      decorationColor: c.textSecondary,
                    ),
                  ),
                ),
                _menu(context, step, isStep: true),
              ]),
            ),
          _addField(
            key: ValueKey('add-step-${s.id}'),
            controller: field,
            hint: 'Add step',
            onSubmit: () => _addStep(s),
            padding: const EdgeInsets.fromLTRB(50, 0, 8, 6),
            small: true,
          ),
        ],
      ],
    );
  }

  Widget _menu(BuildContext context, TodoItem item, {required bool isStep}) {
    final c = context.appColors;
    return PopupMenuButton<String>(
      tooltip: isStep ? 'Step options' : 'Subtask options',
      icon: Icon(FluentIcons.more_vertical_20_regular, size: 18, color: c.textSecondary),
      onSelected: (v) => v == 'rename' ? _rename(item, isStep: isStep) : _deleteChild(item, isStep: isStep),
      itemBuilder: (_) => const [
        PopupMenuItem(value: 'rename', child: Text('Rename')),
        PopupMenuItem(value: 'delete', child: Text('Delete')),
      ],
    );
  }

  Widget _addField({
    Key? key,
    required TextEditingController controller,
    required String hint,
    required VoidCallback onSubmit,
    required EdgeInsets padding,
    FocusNode? focusNode,
    bool small = false,
  }) {
    final c = context.appColors;
    return Padding(
      key: key,
      padding: padding,
      child: Row(children: [
        Icon(FluentIcons.add_20_regular, size: small ? 16 : 20, color: c.primary),
        const SizedBox(width: 10),
        Expanded(
          child: TextField(
            controller: controller,
            focusNode: focusNode,
            textCapitalization: TextCapitalization.sentences,
            textInputAction: TextInputAction.done,
            style: TextStyle(fontSize: small ? 14 : 15, color: c.textPrimary),
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: TextStyle(color: c.primary, fontWeight: FontWeight.w600, fontSize: small ? 14 : 15),
              border: InputBorder.none,
              enabledBorder: InputBorder.none,
              focusedBorder: InputBorder.none,
              filled: false,
              contentPadding: const EdgeInsets.symmetric(vertical: 12),
            ),
            // Keeps the keyboard open so several items can be added in a row.
            onEditingComplete: () {},
            onSubmitted: (_) => onSubmit(),
          ),
        ),
      ]),
    );
  }
}

class _RenameDialog extends StatefulWidget {
  final String title;
  final String initial;
  const _RenameDialog({required this.title, required this.initial});

  @override
  State<_RenameDialog> createState() => _RenameDialogState();
}

class _RenameDialogState extends State<_RenameDialog> {
  late final _controller = TextEditingController(text: widget.initial);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.title),
      content: TextField(
        controller: _controller,
        autofocus: true,
        textCapitalization: TextCapitalization.sentences,
        onSubmitted: (v) => Navigator.pop(context, v),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
        FilledButton(onPressed: () => Navigator.pop(context, _controller.text), child: const Text('Save')),
      ],
    );
  }
}
