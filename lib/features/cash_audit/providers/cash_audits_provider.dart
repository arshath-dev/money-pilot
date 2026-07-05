import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../data/models/cash_audit_model.dart';
import '../../../data/repositories/providers.dart';

final cashAuditsProvider = FutureProvider<List<CashAuditModel>>((ref) async {
  final repo = ref.watch(cashAuditRepositoryProvider);
  return await repo.getCashAudits();
});
