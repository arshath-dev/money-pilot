import 'package:drift/drift.dart';
import '../local/app_database.dart';
import '../models/cash_audit_model.dart';
import 'cash_audit_repository.dart';

class DriftCashAuditRepository implements CashAuditRepository {
  final AppDatabase _db;

  DriftCashAuditRepository(this._db);

  @override
  Future<List<CashAuditModel>> getCashAudits() async {
    final query = _db.select(_db.cashAudits);
    query.orderBy([(a) => OrderingTerm(expression: a.auditDate, mode: OrderingMode.desc)]);
    final rows = await query.get();
    return rows.map(_mapToModel).toList();
  }

  @override
  Future<List<CashAuditModel>> getCashAuditsByAccountId(String accountId) async {
    final query = _db.select(_db.cashAudits)..where((a) => a.accountId.equals(accountId));
    query.orderBy([(a) => OrderingTerm(expression: a.auditDate, mode: OrderingMode.desc)]);
    final rows = await query.get();
    return rows.map(_mapToModel).toList();
  }

  @override
  Future<CashAuditModel?> getCashAuditById(String id) async {
    final query = _db.select(_db.cashAudits)..where((a) => a.id.equals(id));
    final row = await query.getSingleOrNull();
    if (row == null) return null;
    return _mapToModel(row);
  }

  @override
  Future<void> addCashAudit(CashAuditModel audit) async {
    await _db.into(_db.cashAudits).insert(_mapToCompanion(audit));
  }

  @override
  Future<void> updateCashAudit(CashAuditModel audit) async {
    await _db.update(_db.cashAudits).replace(_mapToCompanion(audit));
  }

  @override
  Future<void> deleteCashAudit(String id) async {
    await (_db.delete(_db.cashAudits)..where((a) => a.id.equals(id))).go();
  }

  CashAuditModel _mapToModel(CashAudit row) {
    return CashAuditModel(
      id: row.id,
      accountId: row.accountId,
      auditDate: row.auditDate,
      expectedCash: row.expectedCash,
      actualCash: row.actualCash,
      difference: row.difference,
      linkedTransactionId: row.linkedTransactionId,
      note: row.note,
      createdAt: row.createdAt,
      updatedAt: row.updatedAt,
    );
  }

  CashAuditsCompanion _mapToCompanion(CashAuditModel model) {
    return CashAuditsCompanion(
      id: Value(model.id),
      accountId: Value(model.accountId),
      auditDate: Value(model.auditDate),
      expectedCash: Value(model.expectedCash),
      actualCash: Value(model.actualCash),
      difference: Value(model.difference),
      linkedTransactionId: Value(model.linkedTransactionId),
      note: Value(model.note),
      createdAt: Value(model.createdAt),
      updatedAt: Value(model.updatedAt),
    );
  }
}
