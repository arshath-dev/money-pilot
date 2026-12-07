import 'package:drift/drift.dart';

class Notes extends Table {
  TextColumn get id => text()();
  TextColumn get title => text()();
  TextColumn get content => text()();
  TextColumn get type => text()();
  TextColumn get category => text().nullable()();
  TextColumn get priority => text().withDefault(const Constant('medium'))();
  TextColumn get status => text().withDefault(const Constant('open'))();
  BoolColumn get pinned => boolean().withDefault(const Constant(false))();
  BoolColumn get favorite => boolean().withDefault(const Constant(false))();
  DateTimeColumn get reminderAt => dateTime().nullable()();
  
  // Context linking
  TextColumn get linkedClientId => text().nullable()();
  TextColumn get linkedProjectId => text().nullable()();
  TextColumn get linkedTransactionId => text().nullable()();
  TextColumn get linkedPendingPaymentId => text().nullable()();
  TextColumn get linkedSubscriptionId => text().nullable()();
  TextColumn get linkedWishlistId => text().nullable()();
  TextColumn get linkedTravelId => text().nullable()();
  TextColumn get linkedAccountId => text().nullable()();
  TextColumn get linkedPersonName => text().nullable()();
  
  TextColumn get tagsJson => text().withDefault(const Constant('[]'))();
  
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();
  DateTimeColumn get deletedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}
