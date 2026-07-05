import 'package:drift/drift.dart';

class BackupLogsTable extends Table {
  TextColumn get id => text()();
  TextColumn get type => text()(); // json_export, json_import, csv_export
  TextColumn get status => text()(); // success, failed
  TextColumn get filePath => text().nullable()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  TextColumn get note => text().nullable()();

  @override
  String get tableName => 'backup_logs';

  @override
  Set<Column> get primaryKey => {id};
}
