import 'package:drift/drift.dart';

class PendingPayments extends Table {
  TextColumn get id => text()();
  TextColumn get type => text()(); // 'receivable', 'payable'
  TextColumn get personOrClient => text()();
  RealColumn get amount => real()();
  RealColumn get remainingAmount => real().nullable()();
  DateTimeColumn get dueDate => dateTime()();
  TextColumn get status => text()(); // 'pending', 'paid', 'overdue'
  TextColumn get linkedTransactionId => text().nullable()();
  TextColumn get linkedTravelId => text().nullable()();
  TextColumn get linkedClientId => text().nullable()();
  TextColumn get linkedProjectId => text().nullable()();
  TextColumn get note => text().nullable()();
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
