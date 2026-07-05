import 'package:drift/drift.dart';
import '../local/app_database.dart';
import '../models/bill_model.dart';
import 'bill_repository.dart';

class DriftBillRepository implements BillRepository {
  final AppDatabase _db;

  DriftBillRepository(this._db);

  @override
  Future<List<BillModel>> getBills() async {
    final query = _db.select(_db.bills)..where((t) => t.deletedAt.isNull());
    final results = await query.get();
    return results.map(_mapToModel).toList();
  }

  @override
  Future<BillModel?> getBillById(String id) async {
    final query = _db.select(_db.bills)..where((t) => t.id.equals(id));
    final result = await query.getSingleOrNull();
    return result != null ? _mapToModel(result) : null;
  }

  @override
  Future<void> insertBill(BillModel item) async {
    await _db.into(_db.bills).insert(BillsCompanion.insert(
      id: item.id,
      name: item.name,
      amount: item.amount,
      dueDate: item.dueDate,
      frequency: item.frequency,
      status: Value(item.status),
      reminderEnabled: Value(item.reminderEnabled),
      accountId: item.accountId,
      createdAt: Value(item.createdAt),
      updatedAt: Value(item.updatedAt ?? item.createdAt),
    ));
  }

  @override
  Future<void> updateBill(BillModel item) async {
    await _db.update(_db.bills).replace(BillsCompanion(
      id: Value(item.id),
      name: Value(item.name),
      amount: Value(item.amount),
      dueDate: Value(item.dueDate),
      frequency: Value(item.frequency),
      status: Value(item.status),
      reminderEnabled: Value(item.reminderEnabled),
      accountId: Value(item.accountId),
      createdAt: Value(item.createdAt),
      updatedAt: Value(item.updatedAt ?? DateTime.now()),
      deletedAt: Value(item.deletedAt),
    ));
  }

  @override
  Future<void> deleteBill(String id) async {
    await (_db.update(_db.bills)..where((t) => t.id.equals(id))).write(
      BillsCompanion(deletedAt: Value(DateTime.now())),
    );
  }

  BillModel _mapToModel(Bill result) {
    return BillModel(
      id: result.id,
      name: result.name,
      amount: result.amount,
      dueDate: result.dueDate,
      status: result.status,
      frequency: result.frequency,
      reminderEnabled: result.reminderEnabled,
      accountId: result.accountId,
      createdAt: result.createdAt,
      updatedAt: result.updatedAt,
      deletedAt: result.deletedAt,
    );
  }
}
