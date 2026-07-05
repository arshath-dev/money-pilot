import 'package:drift/drift.dart';
import '../local/app_database.dart';
import '../models/recurring_transaction_model.dart';
import 'recurring_transaction_repository.dart';

class DriftRecurringTransactionRepository implements RecurringTransactionRepository {
  final AppDatabase _db;

  DriftRecurringTransactionRepository(this._db);

  @override
  Future<List<RecurringTransactionModel>> getRecurringTransactions({String? status}) async {
    final query = _db.select(_db.recurringTransactions)
      ..where((tbl) => tbl.deletedAt.isNull());
      
    if (status != null) {
      query.where((tbl) => tbl.status.equals(status));
    }
    
    query.orderBy([(t) => OrderingTerm(expression: t.nextDueDate, mode: OrderingMode.asc)]);
    
    final rows = await query.get();
    return rows.map(_mapToModel).toList();
  }

  @override
  Future<RecurringTransactionModel?> getRecurringTransactionById(String id) async {
    final query = _db.select(_db.recurringTransactions)..where((tbl) => tbl.id.equals(id));
    final row = await query.getSingleOrNull();
    if (row == null) return null;
    return _mapToModel(row);
  }

  @override
  Future<void> insertRecurringTransaction(RecurringTransactionModel recurring) async {
    await _db.into(_db.recurringTransactions).insert(_mapToCompanion(recurring));
  }

  @override
  Future<void> updateRecurringTransaction(RecurringTransactionModel recurring) async {
    await _db.update(_db.recurringTransactions).replace(_mapToCompanion(recurring));
  }

  @override
  Future<void> deleteRecurringTransaction(String id) async {
    await (_db.delete(_db.recurringTransactions)..where((tbl) => tbl.id.equals(id))).go();
  }

  RecurringTransactionModel _mapToModel(RecurringTransaction r) {
    return RecurringTransactionModel(
      id: r.id,
      title: r.title,
      type: r.type,
      amount: r.amount,
      categoryId: r.categoryId,
      accountId: r.accountId,
      frequency: r.frequency,
      startDate: r.startDate,
      nextDueDate: r.nextDueDate,
      endDate: r.endDate,
      autoCreateTransaction: r.autoCreateTransaction,
      reminderEnabled: r.reminderEnabled,
      note: r.note,
      status: r.status,
      createdAt: r.createdAt,
      updatedAt: r.updatedAt,
      remoteId: r.remoteId,
      syncStatus: r.syncStatus,
      lastSyncedAt: r.lastSyncedAt,
      deletedAt: r.deletedAt,
      deviceId: r.deviceId,
    );
  }

  RecurringTransactionsCompanion _mapToCompanion(RecurringTransactionModel r) {
    return RecurringTransactionsCompanion(
      id: Value(r.id),
      title: Value(r.title),
      type: Value(r.type),
      amount: Value(r.amount),
      categoryId: Value(r.categoryId),
      accountId: Value(r.accountId),
      frequency: Value(r.frequency),
      startDate: Value(r.startDate),
      nextDueDate: Value(r.nextDueDate),
      endDate: Value(r.endDate),
      autoCreateTransaction: Value(r.autoCreateTransaction),
      reminderEnabled: Value(r.reminderEnabled),
      note: Value(r.note),
      status: Value(r.status),
      createdAt: Value(r.createdAt),
      updatedAt: Value(r.updatedAt),
      remoteId: Value(r.remoteId),
      syncStatus: Value(r.syncStatus),
      lastSyncedAt: Value(r.lastSyncedAt),
      deletedAt: Value(r.deletedAt),
      deviceId: Value(r.deviceId),
    );
  }
}
