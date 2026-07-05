import 'package:drift/drift.dart';

class Travels extends Table {
  TextColumn get id => text()();
  TextColumn get title => text()();
  TextColumn get destination => text()();
  TextColumn get tripType => text()(); // 'solo', 'friends', 'family', 'business', 'couple', 'client_work', 'other'
  DateTimeColumn get startDate => dateTime()();
  DateTimeColumn get endDate => dateTime()();
  RealColumn get budgetAmount => real()();
  IntColumn get peopleCount => integer()();
  TextColumn get status => text()(); // 'planned', 'active', 'completed', 'cancelled', 'archived'
  TextColumn get note => text().nullable()();
  
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get deletedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}
