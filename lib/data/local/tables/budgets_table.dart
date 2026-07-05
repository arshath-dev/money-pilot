import 'package:drift/drift.dart';

class Budgets extends Table {
  TextColumn get id => text()();
  IntColumn get month => integer()();
  IntColumn get year => integer()();
  TextColumn get categoryId => text().nullable()();
  TextColumn get lifeArea => text().nullable()(); // null means generic budget, unless categoryId is set
  RealColumn get limitAmount => real()();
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
