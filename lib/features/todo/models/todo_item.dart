/// Priority values stored for a task, lowest first.
class TodoPriority {
  static const none = 'none';
  static const low = 'low';
  static const medium = 'medium';
  static const high = 'high';

  static const all = [none, low, medium, high];
  static const labels = {none: 'None', low: 'Low', medium: 'Medium', high: 'High'};

  /// Higher number = more urgent, for sorting.
  static int rank(String p) => switch (p) { high => 3, medium => 2, low => 1, _ => 0 };
}

/// A task with its subtasks; each subtask holds its steps in [children].
class TodoItem {
  final String id;
  final String? parentId;
  final String title;
  final String? notes;
  final String priority;
  final DateTime? dueDate;
  final bool isDone;
  final DateTime? completedAt;
  final int sortOrder;
  final DateTime createdAt;
  final List<TodoItem> children;

  const TodoItem({
    required this.id,
    this.parentId,
    required this.title,
    this.notes,
    this.priority = TodoPriority.none,
    this.dueDate,
    this.isDone = false,
    this.completedAt,
    this.sortOrder = 0,
    required this.createdAt,
    this.children = const [],
  });

  int get doneChildren => children.where((c) => c.isDone).length;

  bool get hasNotes => notes != null && notes!.trim().isNotEmpty;

  /// The due day at midnight, or null.
  DateTime? get dueDay => dueDate == null ? null : DateTime(dueDate!.year, dueDate!.month, dueDate!.day);

  static DateTime _today() {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day);
  }

  bool get isOverdue => !isDone && dueDay != null && dueDay!.isBefore(_today());
  bool get isDueToday => dueDay != null && dueDay == _today();

  TodoItem withChildren(List<TodoItem> kids) => TodoItem(
        id: id,
        parentId: parentId,
        title: title,
        notes: notes,
        priority: priority,
        dueDate: dueDate,
        isDone: isDone,
        completedAt: completedAt,
        sortOrder: sortOrder,
        createdAt: createdAt,
        children: kids,
      );
}
