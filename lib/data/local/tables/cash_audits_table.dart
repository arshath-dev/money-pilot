import 'package:drift/drift.dart';

class CashAudits extends Table {
  TextColumn get id => text()();
  TextColumn get accountId => text()();
  DateTimeColumn get auditDate => dateTime()();
  RealColumn get expectedCash => real()();
  RealColumn get actualCash => real()();
  RealColumn get difference => real()();
  TextColumn get linkedTransactionId => text().nullable()();
  TextColumn get note => text().nullable()();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}
