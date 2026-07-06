import 'package:drift/drift.dart';
import '../local/app_database.dart';
import '../models/investment_model.dart';
import 'investment_repository.dart';

class DriftInvestmentRepository implements InvestmentRepository {
  final AppDatabase _db;

  DriftInvestmentRepository(this._db);

  @override
  Future<List<InvestmentModel>> getInvestments() async {
    final query = _db.select(_db.investments)..where((tbl) => tbl.deletedAt.isNull());
    final rows = await query.get();
    return rows.map(_mapToModel).toList();
  }

  @override
  Future<InvestmentModel?> getInvestmentById(String id) async {
    final query = _db.select(_db.investments)..where((tbl) => tbl.id.equals(id));
    final row = await query.getSingleOrNull();
    if (row == null) return null;
    return _mapToModel(row);
  }

  @override
  Future<void> insertInvestment(InvestmentModel item) async {
    await _db.into(_db.investments).insert(_mapToCompanion(item));
  }

  @override
  Future<void> updateInvestment(InvestmentModel item) async {
    await _db.update(_db.investments).replace(_mapToCompanion(item));
  }

  @override
  Future<void> deleteInvestment(String id) async {
    await (_db.update(_db.investments)..where((tbl) => tbl.id.equals(id)))
        .write(InvestmentsCompanion(deletedAt: Value(DateTime.now())));
  }

  InvestmentModel _mapToModel(Investment inv) {
    return InvestmentModel(
      id: inv.id,
      name: inv.name,
      type: inv.type,
      amountInvested: inv.amountInvested,
      currentValue: inv.currentValue,
      status: inv.status,
      createdAt: inv.createdAt,
      updatedAt: inv.updatedAt,
      deletedAt: inv.deletedAt,
      remoteId: inv.remoteId,
      syncStatus: inv.syncStatus,
      lastSyncedAt: inv.lastSyncedAt,
      deviceId: inv.deviceId,
    );
  }

  InvestmentsCompanion _mapToCompanion(InvestmentModel inv) {
    return InvestmentsCompanion(
      id: Value(inv.id),
      name: Value(inv.name),
      type: Value(inv.type),
      amountInvested: Value(inv.amountInvested),
      currentValue: Value(inv.currentValue),
      status: Value(inv.status),
      createdAt: Value(inv.createdAt),
      updatedAt: Value(inv.updatedAt ?? DateTime.now()),
      deletedAt: Value(inv.deletedAt),
      remoteId: Value(inv.remoteId),
      syncStatus: Value(inv.syncStatus),
      lastSyncedAt: Value(inv.lastSyncedAt),
      deviceId: Value(inv.deviceId),
    );
  }
}
