import 'package:drift/drift.dart';

class SecureVaultMetadata extends Table {
  IntColumn get id => integer().autoIncrement()();
  BoolColumn get isSetup => boolean().withDefault(const Constant(false))();
  
  TextColumn get kdfAlgorithm => text()();
  TextColumn get kdfParamsJson => text()();
  TextColumn get salt => text()();
  
  TextColumn get encryptedVaultKey => text()();
  TextColumn get vaultKeyNonce => text()();
  TextColumn get vaultKeyMac => text()();
  
  BoolColumn get biometricEnabled => boolean().withDefault(const Constant(false))();
  IntColumn get autoLockMinutes => integer().withDefault(const Constant(5))();
  
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();
}
