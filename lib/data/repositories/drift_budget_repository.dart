import 'package:drift/drift.dart';
import '../local/app_database.dart';
import '../models/budget_model.dart';
import 'budget_repository.dart';

class DriftBudgetRepository implements BudgetRepository {
  final AppDatabase _db;

  DriftBudgetRepository(this._db);

  @override
  Future<List<BudgetModel>> getBudgets({int? month, int? year}) async {
    final query = _db.select(_db.budgets)
      ..where((tbl) => tbl.deletedAt.isNull());
      
    if (month != null) {
      query.where((tbl) => tbl.month.equals(month));
    }
    if (year != null) {
      query.where((tbl) => tbl.year.equals(year));
    }
    
    final rows = await query.get();
    return rows.map(_mapToModel).toList();
  }

  @override
  Future<BudgetModel?> getBudgetById(String id) async {
    final query = _db.select(_db.budgets)..where((tbl) => tbl.id.equals(id));
    final row = await query.getSingleOrNull();
    if (row == null) return null;
    return _mapToModel(row);
  }

  @override
  Future<void> insertBudget(BudgetModel budget) async {
    await _db.into(_db.budgets).insert(_mapToCompanion(budget));
  }

  @override
  Future<void> updateBudget(BudgetModel budget) async {
    await _db.update(_db.budgets).replace(_mapToCompanion(budget));
  }

  @override
  Future<void> deleteBudget(String id) async {
    await (_db.delete(_db.budgets)..where((tbl) => tbl.id.equals(id))).go();
  }

  BudgetModel _mapToModel(Budget b) {
    return BudgetModel(
      id: b.id,
      month: b.month,
      year: b.year,
      categoryId: b.categoryId,
      lifeArea: b.lifeArea,
      limitAmount: b.limitAmount,
      createdAt: b.createdAt,
      updatedAt: b.updatedAt,
      remoteId: b.remoteId,
      syncStatus: b.syncStatus,
      lastSyncedAt: b.lastSyncedAt,
      deletedAt: b.deletedAt,
      deviceId: b.deviceId,
    );
  }

  BudgetsCompanion _mapToCompanion(BudgetModel b) {
    return BudgetsCompanion(
      id: Value(b.id),
      month: Value(b.month),
      year: Value(b.year),
      categoryId: Value(b.categoryId),
      limitAmount: Value(b.limitAmount),
      createdAt: Value(b.createdAt),
      updatedAt: Value(b.updatedAt),
      remoteId: Value(b.remoteId),
      syncStatus: Value(b.syncStatus),
      lastSyncedAt: Value(b.lastSyncedAt),
      deletedAt: Value(b.deletedAt),
      deviceId: Value(b.deviceId),
    );
  }
}
