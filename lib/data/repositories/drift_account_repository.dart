import 'package:drift/drift.dart';
import '../local/app_database.dart';
import '../models/account_model.dart';
import 'account_repository.dart';

class DriftAccountRepository implements AccountRepository {
  final AppDatabase _db;

  DriftAccountRepository(this._db);

  @override
  Future<List<AccountModel>> getAccounts() async {
    final query = _db.select(_db.accounts)
      ..where((tbl) => tbl.deletedAt.isNull());
    final accounts = await query.get();
    return accounts.map(_mapToModel).toList();
  }

  @override
  Future<AccountModel?> getAccountById(String id) async {
    final query = _db.select(_db.accounts)..where((tbl) => tbl.id.equals(id));
    final account = await query.getSingleOrNull();
    if (account == null) return null;
    return _mapToModel(account);
  }

  @override
  Future<void> insertAccount(AccountModel account) async {
    await _db.into(_db.accounts).insertOnConflictUpdate(_mapToCompanion(account));
  }

  @override
  Future<void> updateAccount(AccountModel account) async {
    await _db.update(_db.accounts).replace(_mapToCompanion(account));
  }

  @override
  Future<void> deleteAccount(String id) async {
    await (_db.delete(_db.accounts)..where((tbl) => tbl.id.equals(id))).go();
  }

  AccountModel _mapToModel(Account a) {
    return AccountModel(
      id: a.id,
      name: a.name,
      type: a.type,
      openingBalance: a.openingBalance,
      currentBalance: a.currentBalance,
      icon: a.icon,
      color: a.color,
      createdAt: a.createdAt,
      updatedAt: a.updatedAt,
      remoteId: a.remoteId,
      syncStatus: a.syncStatus,
      lastSyncedAt: a.lastSyncedAt,
      deletedAt: a.deletedAt,
      deviceId: a.deviceId,
    );
  }

  AccountsCompanion _mapToCompanion(AccountModel a) {
    return AccountsCompanion(
      id: Value(a.id),
      name: Value(a.name),
      type: Value(a.type),
      openingBalance: Value(a.openingBalance),
      currentBalance: Value(a.currentBalance),
      icon: Value(a.icon),
      color: Value(a.color),
      createdAt: Value(a.createdAt),
      updatedAt: Value(a.updatedAt),
      remoteId: Value(a.remoteId),
      syncStatus: Value(a.syncStatus),
      lastSyncedAt: Value(a.lastSyncedAt),
      deletedAt: Value(a.deletedAt),
      deviceId: Value(a.deviceId),
    );
  }
}
