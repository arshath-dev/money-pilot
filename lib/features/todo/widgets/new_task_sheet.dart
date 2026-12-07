import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fluentui_system_icons/fluentui_system_icons.dart';

import '../../../core/theme/app_colors_extension.dart';
import '../../../core/widgets/app_ui.dart';
import '../models/todo_item.dart';
import '../providers/todo_provider.dart';
import 'todo_ui.dart';

Future<void> showNewTaskSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: context.appColors.surface,
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(26))),
    builder: (_) => const _NewTaskSheet(),
  );
}

class _NewTaskSheet extends ConsumerStatefulWidget {
  const _NewTaskSheet();

  @override
  ConsumerState<_NewTaskSheet> createState() => _NewTaskSheetState();
}

class _NewTaskSheetState extends ConsumerState<_NewTaskSheet> {
  final _title = TextEditingController();
  final _notes = TextEditingController();
  final _notesFocus = FocusNode();
  final List<TextEditingController> _subtasks = [];
  final List<FocusNode> _subtaskFocus = [];
  String _priority = TodoPriority.none;
  DateTime? _due;
  bool _showNotes = false;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _title.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _title.dispose();
    _notes.dispose();
    _notesFocus.dispose();
    for (final c in _subtasks) {
      c.dispose();
    }
    for (final f in _subtaskFocus) {
      f.dispose();
    }
    super.dispose();
  }

  DateTime _day(int offset) {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day + offset);
  }

  bool _isDay(int offset) => _due != null && _due == _day(offset);

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _due ?? _day(0),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null) setState(() => _due = DateTime(picked.year, picked.month, picked.day));
  }

  /// Moves the cursor to a field that appears in this frame. (autofocus
  /// does nothing while the title field still has focus.)
  void _focusSoon(FocusNode node) => WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) node.requestFocus();
      });

  void _showNotesField() {
    setState(() => _showNotes = true);
    _focusSoon(_notesFocus);
  }

  void _addSubtaskField() {
    final focus = FocusNode();
    setState(() {
      _subtasks.add(TextEditingController());
      _subtaskFocus.add(focus);
    });
    _focusSoon(focus);
  }

  void _removeSubtaskField(int i) {
    setState(() {
      _subtasks.removeAt(i).dispose();
      _subtaskFocus.removeAt(i).dispose();
    });
  }

  Future<void> _save() async {
    if (_title.text.trim().isEmpty || _saving) return;
    setState(() => _saving = true);
    await ref.read(todoRepositoryProvider).addTask(
          title: _title.text,
          notes: _notes.text,
          priority: _priority,
          dueDate: _due,
          subtasks: [for (final c in _subtasks) c.text],
        );
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    final label = TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: c.textSecondary);
    final pickedOther = _due != null && !_isDay(0) && !_isDay(1);

    Widget dateChip(String text, bool selected, VoidCallback onTap, {IconData? icon}) => ChoiceChip(
          label: Text(text),
          avatar: icon == null ? null : Icon(icon, size: 16),
          selected: selected,
          showCheckmark: false,
          onSelected: (_) => onTap(),
        );

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 10, 20, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Center(
              child: Container(width: 40, height: 5, decoration: BoxDecoration(color: c.border, borderRadius: BorderRadius.circular(3))),
            ),
            const SizedBox(height: 12),
            Row(children: [
              Expanded(child: Text('New task', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: c.textPrimary))),
              IconButton(
                tooltip: 'Close',
                onPressed: () => Navigator.pop(context),
                icon: const Icon(FluentIcons.dismiss_24_regular),
              ),
            ]),
            const SizedBox(height: 8),
            TextField(
              controller: _title,
              autofocus: true,
              textCapitalization: TextCapitalization.sentences,
              textInputAction: TextInputAction.done,
              onSubmitted: (_) => _save(),
              decoration: const InputDecoration(labelText: 'Task', hintText: 'What do you need to do?'),
            ),
            const SizedBox(height: 18),
            Text('Priority', style: label),
            const SizedBox(height: 8),
            AppSegmented<String>(
              segments: [for (final p in TodoPriority.all) AppSegment(p, TodoPriority.labels[p]!)],
              selected: _priority,
              selectedColor: todoPriorityColor(context, _priority),
              onChanged: (p) => setState(() => _priority = p),
            ),
            const SizedBox(height: 18),
            Text('Priority date', style: label),
            const SizedBox(height: 8),
            Wrap(spacing: 8, runSpacing: 8, children: [
              dateChip('Today', _isDay(0), () => setState(() => _due = _day(0))),
              dateChip('Tomorrow', _isDay(1), () => setState(() => _due = _day(1))),
              dateChip(pickedOther ? todoDueLabel(_due!) : 'Pick date', pickedOther, _pickDate,
                  icon: FluentIcons.calendar_ltr_20_regular),
              dateChip('No date', _due == null, () => setState(() => _due = null)),
            ]),
            const SizedBox(height: 18),
            if (_showNotes) ...[
              TextField(
                controller: _notes,
                focusNode: _notesFocus,
                minLines: 2,
                maxLines: 5,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(labelText: 'Notes'),
              ),
              const SizedBox(height: 12),
            ],
            for (var i = 0; i < _subtasks.length; i++) ...[
              TextField(
                controller: _subtasks[i],
                focusNode: _subtaskFocus[i],
                textCapitalization: TextCapitalization.sentences,
                textInputAction: TextInputAction.next,
                // Enter on the last subtask starts another one.
                onSubmitted: (_) => i == _subtasks.length - 1 ? _addSubtaskField() : _subtaskFocus[i + 1].requestFocus(),
                decoration: InputDecoration(
                  labelText: 'Subtask ${i + 1}',
                  prefixIcon: const Icon(FluentIcons.checkbox_unchecked_20_regular),
                  suffixIcon: IconButton(
                    tooltip: 'Remove subtask',
                    icon: const Icon(FluentIcons.dismiss_16_regular),
                    onPressed: () => _removeSubtaskField(i),
                  ),
                ),
              ),
              const SizedBox(height: 8),
            ],
            AppListGroup(dividerIndent: 52, children: [
              if (!_showNotes)
                AppListRow(
                  icon: FluentIcons.note_24_regular,
                  title: 'Add notes',
                  showChevron: true,
                  onTap: _showNotesField,
                ),
              AppListRow(
                icon: FluentIcons.task_list_ltr_24_regular,
                title: _subtasks.isEmpty ? 'Add subtasks' : 'Add another subtask',
                showChevron: true,
                onTap: _addSubtaskField,
              ),
            ]),
            const SizedBox(height: 20),
            FilledButton(
              onPressed: _title.text.trim().isEmpty || _saving ? null : _save,
              style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(54)),
              child: const Text('Add task', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
            ),
          ],
        ),
      ),
    );
  }
}
