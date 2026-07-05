import '../models/cash_audit_model.dart';

abstract class CashAuditRepository {
  Future<List<CashAuditModel>> getCashAudits();
  Future<List<CashAuditModel>> getCashAuditsByAccountId(String accountId);
  Future<CashAuditModel?> getCashAuditById(String id);
  Future<void> addCashAudit(CashAuditModel audit);
  Future<void> updateCashAudit(CashAuditModel audit);
  Future<void> deleteCashAudit(String id);
}
