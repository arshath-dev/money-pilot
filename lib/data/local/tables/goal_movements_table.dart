import 'package:drift/drift.dart';

class GoalMovements extends Table {
  TextColumn get id => text()();
  TextColumn get goalId => text()();
  TextColumn get type => text()(); // 'contribution', 'withdrawal'
  RealColumn get amount => real()();
  TextColumn get accountId => text()();
  DateTimeColumn get date => dateTime()();
  TextColumn get note => text().nullable()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();

  // Sync-ready fields
  TextColumn get remoteId => text().nullable()();
  TextColumn get syncStatus => text().withDefault(const Constant('local_only'))();
  DateTimeColumn get lastSyncedAt => dateTime().nullable()();
  DateTimeColumn get deletedAt => dateTime().nullable()();
  TextColumn get deviceId => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}
