import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../../core/utils/text_utils.dart';
import '../../../data/local/app_database.dart';
import '../../../data/repositories/providers.dart';
import '../models/todo_item.dart';

final todoRepositoryProvider = Provider<TodoRepository>((ref) => TodoRepository(ref.watch(databaseProvider)));

/// Every main task (not deleted), each with its subtasks and their steps.
final todosProvider = StreamProvider<List<TodoItem>>((ref) => ref.watch(todoRepositoryProvider).watchTasks());

/// One main task by id; null once it is deleted.
final todoByIdProvider = Provider.family<AsyncValue<TodoItem?>, String>((ref, id) {
  return ref.watch(todosProvider).whenData((tasks) => tasks.where((t) => t.id == id).firstOrNull);
});

/// Open main tasks that are overdue or due today, for Home and More.
final todoAttentionProvider = Provider<({int overdue, int dueToday})>((ref) {
  final tasks = ref.watch(todosProvider).valueOrNull ?? const <TodoItem>[];
  final open = tasks.where((t) => !t.isDone);
  return (overdue: open.where((t) => t.isOverdue).length, dueToday: open.where((t) => t.isDueToday).length);
});

class TodoRepository {
  TodoRepository(this._db);
  final AppDatabase _db;
  static const _uuid = Uuid();

  Stream<List<TodoItem>> watchTasks() {
    final query = _db.select(_db.todos)
      ..where((t) => t.deletedAt.isNull())
      ..orderBy([(t) => OrderingTerm(expression: t.sortOrder), (t) => OrderingTerm(expression: t.createdAt)]);
    return query.watch().map(_buildTree);
  }

  List<TodoItem> _buildTree(List<Todo> rows) {
    final byParent = <String?, List<Todo>>{};
    for (final r in rows) {
      byParent.putIfAbsent(r.parentId, () => []).add(r);
    }
    TodoItem build(Todo r) => _toItem(r).withChildren([for (final c in byParent[r.id] ?? const <Todo>[]) build(c)]);
    return [for (final r in byParent[null] ?? const <Todo>[]) build(r)];
  }

  TodoItem _toItem(Todo r) => TodoItem(
        id: r.id,
        parentId: r.parentId,
        title: r.title,
        notes: r.notes,
        priority: r.priority,
        dueDate: r.dueDate,
        isDone: r.isDone,
        completedAt: r.completedAt,
        sortOrder: r.sortOrder,
        createdAt: r.createdAt,
      );

  /// Adds a main task (and any subtasks typed with it); returns its id.
  Future<String> addTask({
    required String title,
    String? notes,
    String priority = TodoPriority.none,
    DateTime? dueDate,
    List<String> subtasks = const [],
  }) async {
    final id = _uuid.v4();
    final now = DateTime.now();
    await _db.transaction(() async {
      await _db.into(_db.todos).insert(TodosCompanion.insert(
            id: id,
            title: tidyText(title) ?? 'Task',
            notes: Value(tidyText(notes)),
            priority: Value(priority),
            dueDate: Value(dueDate),
            createdAt: Value(now),
            updatedAt: Value(now),
          ));
      var order = 0;
      for (final s in subtasks) {
        final t = tidyText(s);
        if (t == null) continue;
        await _db.into(_db.todos).insert(TodosCompanion.insert(
              id: _uuid.v4(),
              parentId: Value(id),
              title: t,
              sortOrder: Value(order++),
              createdAt: Value(now),
              updatedAt: Value(now),
            ));
      }
    });
    return id;
  }

  /// Adds a subtask under a task, or a step under a subtask. An open item
  /// under a finished one reopens it.
  Future<void> addChild(String parentId, String title) async {
    final t = tidyText(title);
    if (t == null) return;
    final now = DateTime.now();
    await _db.transaction(() async {
      final siblings = await (_db.select(_db.todos)..where((r) => r.parentId.equals(parentId) & r.deletedAt.isNull())).get();
      final order = siblings.fold<int>(-1, (m, s) => s.sortOrder > m ? s.sortOrder : m) + 1;
      await _db.into(_db.todos).insert(TodosCompanion.insert(
            id: _uuid.v4(),
            parentId: Value(parentId),
            title: t,
            sortOrder: Value(order),
            createdAt: Value(now),
            updatedAt: Value(now),
          ));
      await _reopenAncestors(parentId, now, includeSelf: true);
    });
  }

  Future<void> updateTask(
    String id, {
    String? title,
    String? notes,
    String? priority,
    DateTime? dueDate,
    bool clearDueDate = false,
  }) async {
    final cleanTitle = title == null ? null : tidyText(title);
    await (_db.update(_db.todos)..where((r) => r.id.equals(id))).write(TodosCompanion(
          title: cleanTitle == null ? const Value.absent() : Value(cleanTitle),
          notes: notes == null ? const Value.absent() : Value(tidyText(notes)),
          priority: priority == null ? const Value.absent() : Value(priority),
          dueDate: clearDueDate ? const Value(null) : (dueDate == null ? const Value.absent() : Value(dueDate)),
          updatedAt: Value(DateTime.now()),
        ));
  }

  /// Ticks an item off together with everything under it; unticking one
  /// also reopens the subtask and task above it.
  Future<void> setDone(String id, bool done) async {
    final now = DateTime.now();
    await _db.transaction(() async {
      final ids = done ? await _subtreeIds(id) : [id];
      await (_db.update(_db.todos)..where((r) => r.id.isIn(ids))).write(TodosCompanion(
            isDone: Value(done),
            completedAt: Value(done ? now : null),
            updatedAt: Value(now),
          ));
      if (!done) await _reopenAncestors(id, now);
    });
  }

  /// Hides an item and everything under it; returns the stamp for [undoDelete].
  Future<DateTime> delete(String id) async {
    final stamp = DateTime.now();
    await _db.transaction(() async {
      final ids = await _subtreeIds(id);
      await (_db.update(_db.todos)..where((r) => r.id.isIn(ids) & r.deletedAt.isNull()))
          .write(TodosCompanion(deletedAt: Value(stamp), updatedAt: Value(stamp)));
    });
    return stamp;
  }

  Future<void> undoDelete(String id, DateTime stamp) async {
    await _db.transaction(() async {
      final ids = await _subtreeIds(id, includeDeleted: true);
      await (_db.update(_db.todos)..where((r) => r.id.isIn(ids) & r.deletedAt.equals(stamp)))
          .write(TodosCompanion(deletedAt: const Value(null), updatedAt: Value(DateTime.now())));
    });
  }

  Future<List<String>> _subtreeIds(String id, {bool includeDeleted = false}) async {
    final query = _db.select(_db.todos);
    if (!includeDeleted) query.where((r) => r.deletedAt.isNull());
    final rows = await query.get();
    final ids = <String>[id];
    for (var i = 0; i < ids.length; i++) {
      ids.addAll(rows.where((r) => r.parentId == ids[i]).map((r) => r.id));
    }
    return ids;
  }

  Future<void> _reopenAncestors(String id, DateTime now, {bool includeSelf = false}) async {
    String? current = id;
    var first = true;
    while (current != null) {
      final row = await (_db.select(_db.todos)..where((r) => r.id.equals(current!))).getSingleOrNull();
      if (row == null) return;
      if ((!first || includeSelf) && row.isDone) {
        await (_db.update(_db.todos)..where((r) => r.id.equals(row.id)))
            .write(TodosCompanion(isDone: const Value(false), completedAt: const Value(null), updatedAt: Value(now)));
      }
      first = false;
      current = row.parentId;
    }
  }
}
