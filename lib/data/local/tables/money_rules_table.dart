import 'package:drift/drift.dart';

class MoneyRules extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get matchType => text()(); // 'exact', 'startsWith', 'contains'
  TextColumn get matchText => text()();
  TextColumn get applyCategoryId => text().nullable()();
  TextColumn get applyMoneyAction => text().nullable()();
  TextColumn get applyLifeArea => text().nullable()();
  TextColumn get applyNeedWantType => text().nullable()();
  TextColumn get applySpendingNature => text().nullable()();
  TextColumn get applyAccountId => text().nullable()();
  IntColumn get priority => integer().withDefault(const Constant(0))();
  BoolColumn get isActive => boolean().withDefault(const Constant(true))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get deletedAt => dateTime().nullable()();

  // Sync-ready fields
  TextColumn get remoteId => text().nullable()();
  TextColumn get syncStatus => text().withDefault(const Constant('local_only'))();
  DateTimeColumn get lastSyncedAt => dateTime().nullable()();
  TextColumn get deviceId => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}
