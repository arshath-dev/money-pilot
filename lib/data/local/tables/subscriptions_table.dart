import 'package:drift/drift.dart';

class Subscriptions extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  RealColumn get amount => real()();
  TextColumn get billingCycle => text()(); // monthly, yearly
  DateTimeColumn get nextRenewalDate => dateTime()();
  TextColumn get status => text().withDefault(const Constant('active'))(); // active, paused, cancelled
  TextColumn get note => text().nullable()();
  TextColumn get accountId => text()(); // Account to pay from
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();
  TextColumn get categoryId => text().nullable()();
  TextColumn get lifeArea => text().nullable()();
  TextColumn get needWantType => text().nullable()();
  DateTimeColumn get startDate => dateTime().nullable()();
  DateTimeColumn get cancelledDate => dateTime().nullable()();

  // Sync-ready fields
  TextColumn get remoteId => text().nullable()();
  TextColumn get syncStatus => text().withDefault(const Constant('local_only'))();
  DateTimeColumn get lastSyncedAt => dateTime().nullable()();
  DateTimeColumn get deletedAt => dateTime().nullable()();
  TextColumn get deviceId => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}
