import 'package:drift/drift.dart';

class TravelBookings extends Table {
  TextColumn get id => text()();
  TextColumn get travelId => text()();
  TextColumn get title => text()();
  TextColumn get bookingType => text()(); // 'bus', 'train', 'flight', 'hotel', 'cab', 'activity', 'room_advance', 'other'
  RealColumn get amount => real()();
  DateTimeColumn get bookingDate => dateTime()();
  DateTimeColumn get travelDate => dateTime()();
  TextColumn get paidStatus => text()(); // 'unpaid', 'paid', 'cancelled', 'refunded'
  TextColumn get accountId => text().nullable()(); // Which account was used to pay
  TextColumn get linkedTransactionId => text().nullable()(); // The actual transaction ID
  TextColumn get attachmentPath => text().nullable()();
  TextColumn get note => text().nullable()();
  
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get deletedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}
