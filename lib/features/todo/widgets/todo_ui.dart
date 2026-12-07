import 'package:flutter/material.dart';
import 'package:fluentui_system_icons/fluentui_system_icons.dart';
import 'package:intl/intl.dart';

import '../../../core/theme/app_colors_extension.dart';
import '../models/todo_item.dart';

Color todoPriorityColor(BuildContext context, String priority) {
  final c = context.appColors;
  return switch (priority) {
    TodoPriority.high => c.expense,
    TodoPriority.medium => c.pending,
    TodoPriority.low => c.savings,
    _ => c.textSecondary,
  };
}

/// "Today", "Tomorrow", "Yesterday", a weekday this week, else "7 Dec".
String todoDueLabel(DateTime date) {
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  final day = DateTime(date.year, date.month, date.day);
  final diff = day.difference(today).inDays;
  if (diff == 0) return 'Today';
  if (diff == 1) return 'Tomorrow';
  if (diff == -1) return 'Yesterday';
  if (diff > 1 && diff < 7) return DateFormat('EEEE').format(day);
  return DateFormat(day.year == today.year ? 'd MMM' : 'd MMM yyyy').format(day);
}

/// A short message with an Undo button, e.g. after deleting a task.
void showTodoUndo(ScaffoldMessengerState messenger, String message, VoidCallback onUndo) {
  messenger.hideCurrentSnackBar();
  messenger.showSnackBar(SnackBar(
    behavior: SnackBarBehavior.floating,
    duration: const Duration(seconds: 5),
    content: Text(message),
    action: SnackBarAction(label: 'Undo', onPressed: onUndo),
  ));
}

/// Round tick box for tasks; [square] for subtasks and steps.
class TodoCheckbox extends StatelessWidget {
  final bool value;
  final ValueChanged<bool> onChanged;
  final double size;
  final bool square;
  final Color? ringColor;
  final String label;

  const TodoCheckbox({
    super.key,
    required this.value,
    required this.onChanged,
    required this.label,
    this.size = 26,
    this.square = false,
    this.ringColor,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    final radius = square ? BorderRadius.circular(size * 0.28) : BorderRadius.circular(size);
    return Semantics(
      checked: value,
      label: label,
      button: true,
      child: InkResponse(
        onTap: () => onChanged(!value),
        radius: 24,
        child: Padding(
          // Keeps the touch target near 44px around a smaller box.
          padding: EdgeInsets.all((44 - size) / 2),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 150),
            width: size,
            height: size,
            decoration: BoxDecoration(
              color: value ? c.primary : c.surface,
              borderRadius: radius,
              border: value ? null : Border.all(color: ringColor ?? c.textDisabled, width: 2),
            ),
            child: value ? Icon(Icons.check_rounded, size: size * 0.66, color: Colors.white) : null,
          ),
        ),
      ),
    );
  }
}

/// Priority, date, subtask count and a notes mark under a task title.
class TodoMetaRow extends StatelessWidget {
  final TodoItem task;
  const TodoMetaRow({super.key, required this.task});

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    final small = TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: c.textSecondary);
    final items = <Widget>[
      if (task.priority != TodoPriority.none)
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
          decoration: BoxDecoration(
            color: todoPriorityColor(context, task.priority).withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            Icon(FluentIcons.flag_16_filled, size: 12, color: todoPriorityColor(context, task.priority)),
            const SizedBox(width: 4),
            Text(TodoPriority.labels[task.priority]!,
                style: small.copyWith(fontWeight: FontWeight.w700, color: todoPriorityColor(context, task.priority))),
          ]),
        ),
      if (task.dueDate != null)
        Row(mainAxisSize: MainAxisSize.min, children: [
          Icon(FluentIcons.calendar_ltr_16_regular, size: 13, color: task.isOverdue ? c.expense : c.textSecondary),
          const SizedBox(width: 4),
          Text(todoDueLabel(task.dueDate!), style: small.copyWith(color: task.isOverdue ? c.expense : c.textSecondary)),
        ]),
      if (task.children.isNotEmpty)
        Row(mainAxisSize: MainAxisSize.min, children: [
          Icon(FluentIcons.task_list_ltr_20_regular, size: 13, color: c.textSecondary),
          const SizedBox(width: 4),
          Text('${task.doneChildren}/${task.children.length}', style: small),
        ]),
      if (task.hasNotes) Icon(FluentIcons.note_20_regular, size: 14, color: c.textSecondary, semanticLabel: 'Has notes'),
    ];
    if (items.isEmpty) return const SizedBox.shrink();
    return Wrap(spacing: 10, runSpacing: 4, crossAxisAlignment: WrapCrossAlignment.center, children: items);
  }
}
