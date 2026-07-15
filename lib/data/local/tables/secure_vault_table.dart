import 'package:drift/drift.dart';

@DataClassName('SecureVaultItem')
class SecureVaultItems extends Table {
  TextColumn get id => text()();
  TextColumn get title => text()();
  TextColumn get type => text()(); // e.g., login, bank, card, note
  TextColumn get category => text().nullable()();
  TextColumn get website => text().nullable()();
  TextColumn get appName => text().nullable()();
  TextColumn get encryptedPayload => text()(); // The encrypted JSON string
  TextColumn get nonce => text()(); // Base64 nonce used for encrypting this payload
  TextColumn get mac => text()(); // Base64 MAC used for encrypting this payload
  BoolColumn get favorite => boolean().withDefault(const Constant(false))();
  TextColumn get tagsJson => text().withDefault(const Constant('[]'))();
  TextColumn get passwordStrength => text().nullable()();
  DateTimeColumn get lastPasswordChangeAt => dateTime().nullable()();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();
  DateTimeColumn get deletedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}
