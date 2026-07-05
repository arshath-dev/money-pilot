import 'package:drift/drift.dart';

class Bills extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  RealColumn get amount => real()();
  DateTimeColumn get dueDate => dateTime()();
  TextColumn get frequency => text()(); // daily, weekly, monthly, yearly
  TextColumn get status => text().withDefault(const Constant('unpaid'))(); // unpaid, paid, overdue
  BoolColumn get reminderEnabled => boolean().withDefault(const Constant(true))();
  TextColumn get accountId => text()(); // Account to pay from
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();

  // Sync-ready fields
  TextColumn get remoteId => text().nullable()();
  TextColumn get syncStatus => text().withDefault(const Constant('local_only'))();
  DateTimeColumn get lastSyncedAt => dateTime().nullable()();
  DateTimeColumn get deletedAt => dateTime().nullable()();
  TextColumn get deviceId => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}
