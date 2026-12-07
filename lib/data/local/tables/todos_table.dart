import 'package:drift/drift.dart';

/// To-do tasks. A main task has no [parentId]; its subtasks point at it,
/// and each subtask's steps point at the subtask (three levels at most).
/// Priority, date and notes are used on main tasks only.
class Todos extends Table {
  TextColumn get id => text()();
  TextColumn get parentId => text().nullable()();
  TextColumn get title => text()();
  TextColumn get notes => text().nullable()();
  TextColumn get priority => text().withDefault(const Constant('none'))(); // none, low, medium, high
  DateTimeColumn get dueDate => dateTime().nullable()();
  BoolColumn get isDone => boolean().withDefault(const Constant(false))();
  DateTimeColumn get completedAt => dateTime().nullable()();
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get deletedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}
