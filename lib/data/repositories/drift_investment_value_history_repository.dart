import 'package:drift/drift.dart';
import '../local/app_database.dart';
import '../models/investment_value_history_model.dart';
import 'investment_value_history_repository.dart';

class DriftInvestmentValueHistoryRepository implements InvestmentValueHistoryRepository {
  final AppDatabase _db;

  DriftInvestmentValueHistoryRepository(this._db);

  @override
  Future<List<InvestmentValueHistoryModel>> getHistoryForInvestment(String investmentId) async {
    final query = _db.select(_db.investmentValueHistory)
      ..where((tbl) => tbl.investmentId.equals(investmentId) & tbl.deletedAt.isNull())
      ..orderBy([(tbl) => OrderingTerm(expression: tbl.date, mode: OrderingMode.desc)]);
    final rows = await query.get();
    return rows.map(_mapToModel).toList();
  }

  @override
  Future<void> insertHistory(InvestmentValueHistoryModel history) async {
    await _db.into(_db.investmentValueHistory).insert(_mapToCompanion(history));
  }

  @override
  Future<void> deleteHistory(String id) async {
    await (_db.delete(_db.investmentValueHistory)..where((tbl) => tbl.id.equals(id))).go();
  }

  InvestmentValueHistoryModel _mapToModel(InvestmentValueHistoryData data) {
    return InvestmentValueHistoryModel(
      id: data.id,
      investmentId: data.investmentId,
      value: data.value,
      date: data.date,
      note: data.note,
      createdAt: data.createdAt,
      updatedAt: data.updatedAt,
      deletedAt: data.deletedAt,
      remoteId: data.remoteId,
      syncStatus: data.syncStatus,
      lastSyncedAt: data.lastSyncedAt,
      deviceId: data.deviceId,
    );
  }

  InvestmentValueHistoryCompanion _mapToCompanion(InvestmentValueHistoryModel model) {
    return InvestmentValueHistoryCompanion(
      id: Value(model.id),
      investmentId: Value(model.investmentId),
      value: Value(model.value),
      date: Value(model.date),
      note: Value(model.note),
      createdAt: Value(model.createdAt),
      updatedAt: Value(model.updatedAt ?? DateTime.now()),
      deletedAt: Value(model.deletedAt),
      remoteId: Value(model.remoteId),
      syncStatus: Value(model.syncStatus),
      lastSyncedAt: Value(model.lastSyncedAt),
      deviceId: Value(model.deviceId),
    );
  }
}
