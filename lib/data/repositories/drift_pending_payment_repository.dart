import 'package:drift/drift.dart';
import '../local/app_database.dart';
import '../models/pending_payment_model.dart';
import 'pending_payment_repository.dart';

class DriftPendingPaymentRepository implements PendingPaymentRepository {
  final AppDatabase _db;

  DriftPendingPaymentRepository(this._db);

  @override
  Future<List<PendingPaymentModel>> getPendingPayments() async {
    final query = _db.select(_db.pendingPayments);
    query.where((tbl) => tbl.deletedAt.isNull());
    query.orderBy([(t) => OrderingTerm(expression: t.dueDate, mode: OrderingMode.asc)]);
    final rows = await query.get();
    return rows.map(_mapToModel).toList();
  }

  @override
  Future<PendingPaymentModel?> getPendingPaymentById(String id) async {
    final query = _db.select(_db.pendingPayments)..where((tbl) => tbl.id.equals(id));
    final row = await query.getSingleOrNull();
    if (row == null) return null;
    return _mapToModel(row);
  }

  @override
  Future<void> insertPendingPayment(PendingPaymentModel item) async {
    await _db.into(_db.pendingPayments).insert(_mapToCompanion(item));
  }

  @override
  Future<void> updatePendingPayment(PendingPaymentModel item) async {
    await _db.update(_db.pendingPayments).replace(_mapToCompanion(item));
  }

  @override
  Future<void> deletePendingPayment(String id) async {
    await (_db.delete(_db.pendingPayments)..where((tbl) => tbl.id.equals(id))).go();
  }

  PendingPaymentModel _mapToModel(PendingPayment row) {
    return PendingPaymentModel(
      id: row.id,
      type: row.type,
      personOrClient: row.personOrClient,
      amount: row.amount,
      remainingAmount: row.remainingAmount,
      dueDate: row.dueDate,
      status: row.status,
      linkedTransactionId: row.linkedTransactionId,
      linkedTravelId: row.linkedTravelId,
      linkedClientId: row.linkedClientId,
      linkedProjectId: row.linkedProjectId,
      note: row.note,
      createdAt: row.createdAt,
      updatedAt: row.updatedAt,
      remoteId: row.remoteId,
      syncStatus: row.syncStatus,
      lastSyncedAt: row.lastSyncedAt,
      deletedAt: row.deletedAt,
      deviceId: row.deviceId,
    );
  }

  PendingPaymentsCompanion _mapToCompanion(PendingPaymentModel model) {
    return PendingPaymentsCompanion(
      id: Value(model.id),
      type: Value(model.type),
      personOrClient: Value(model.personOrClient),
      amount: Value(model.amount),
      remainingAmount: Value(model.remainingAmount),
      dueDate: Value(model.dueDate),
      status: Value(model.status),
      linkedTransactionId: Value(model.linkedTransactionId),
      linkedTravelId: Value(model.linkedTravelId),
      linkedClientId: Value(model.linkedClientId),
      linkedProjectId: Value(model.linkedProjectId),
      note: Value(model.note),
      createdAt: Value(model.createdAt),
      updatedAt: Value(model.updatedAt),
      remoteId: Value(model.remoteId),
      syncStatus: Value(model.syncStatus),
      lastSyncedAt: Value(model.lastSyncedAt),
      deletedAt: Value(model.deletedAt),
      deviceId: Value(model.deviceId),
    );
  }
}
