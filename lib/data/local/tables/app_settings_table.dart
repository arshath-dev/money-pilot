import 'package:drift/drift.dart';

class AppSettingsTable extends Table {
  TextColumn get id => text()();
  TextColumn get profileName => text().withDefault(const Constant('User'))();
  TextColumn get currencyCode => text().withDefault(const Constant('INR'))();
  TextColumn get defaultAccountId => text().nullable()();
  TextColumn get themeMode => text().withDefault(const Constant('dark'))(); // dark, light, system
  BoolColumn get privacyModeEnabled => boolean().withDefault(const Constant(false))();
  BoolColumn get appLockEnabled => boolean().withDefault(const Constant(false))();
  TextColumn get pinHash => text().nullable()(); // Store only hash, never raw PIN
  TextColumn get pinSalt => text().nullable()();
  BoolColumn get backupReminderEnabled => boolean().withDefault(const Constant(true))();
  DateTimeColumn get lastBackupAt => dateTime().nullable()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();

  @override
  String get tableName => 'app_settings';

  @override
  Set<Column> get primaryKey => {id};
}
