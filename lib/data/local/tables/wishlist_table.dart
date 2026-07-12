import 'package:drift/drift.dart';

class Wishlist extends Table {
  TextColumn get id => text()();
  TextColumn get itemName => text()();
  RealColumn get estimatedCost => real()();
  TextColumn get priority => text().withDefault(const Constant('medium'))(); // high, medium, low
  DateTimeColumn get targetDate => dateTime().nullable()();
  RealColumn get savedAmount => real().withDefault(const Constant(0.0))();
  TextColumn get status => text().withDefault(const Constant('planned'))(); // planned, saving, bought, cancelled
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();
  TextColumn get categoryId => text().nullable()();
  TextColumn get lifeArea => text().nullable()();
  TextColumn get needWantType => text().nullable()();
  TextColumn get shop => text().nullable()();
  TextColumn get link => text().nullable()();
  TextColumn get note => text().nullable()();
  TextColumn get linkedTransactionId => text().nullable()();

  // Sync-ready fields
  TextColumn get remoteId => text().nullable()();
  TextColumn get syncStatus => text().withDefault(const Constant('local_only'))();
  DateTimeColumn get lastSyncedAt => dateTime().nullable()();
  DateTimeColumn get deletedAt => dateTime().nullable()();
  TextColumn get deviceId => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}
