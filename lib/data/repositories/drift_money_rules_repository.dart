import 'package:drift/drift.dart';
import '../local/app_database.dart';
import '../models/money_rule_model.dart';
import 'money_rules_repository.dart';

class DriftMoneyRulesRepository implements MoneyRulesRepository {
  final AppDatabase _db;

  DriftMoneyRulesRepository(this._db);

  MoneyRuleModel _mapToModel(MoneyRule data) {
    return MoneyRuleModel(
      id: data.id,
      name: data.name,
      matchType: data.matchType,
      matchText: data.matchText,
      applyCategoryId: data.applyCategoryId,
      applyMoneyAction: data.applyMoneyAction,
      applyLifeArea: data.applyLifeArea,
      applyNeedWantType: data.applyNeedWantType,
      applySpendingNature: data.applySpendingNature,
      applyAccountId: data.applyAccountId,
      priority: data.priority,
      isActive: data.isActive,
      createdAt: data.createdAt,
      updatedAt: data.updatedAt,
      deletedAt: data.deletedAt,
      remoteId: data.remoteId,
      syncStatus: data.syncStatus,
      lastSyncedAt: data.lastSyncedAt,
      deviceId: data.deviceId,
    );
  }

  MoneyRulesCompanion _mapToCompanion(MoneyRuleModel model) {
    return MoneyRulesCompanion(
      id: Value(model.id),
      name: Value(model.name),
      matchType: Value(model.matchType),
      matchText: Value(model.matchText),
      applyCategoryId: Value(model.applyCategoryId),
      applyMoneyAction: Value(model.applyMoneyAction),
      applyLifeArea: Value(model.applyLifeArea),
      applyNeedWantType: Value(model.applyNeedWantType),
      applySpendingNature: Value(model.applySpendingNature),
      applyAccountId: Value(model.applyAccountId),
      priority: Value(model.priority),
      isActive: Value(model.isActive),
      createdAt: Value(model.createdAt),
      updatedAt: Value(model.updatedAt),
      deletedAt: Value(model.deletedAt),
      remoteId: Value(model.remoteId),
      syncStatus: Value(model.syncStatus),
      lastSyncedAt: Value(model.lastSyncedAt),
      deviceId: Value(model.deviceId),
    );
  }

  @override
  Future<List<MoneyRuleModel>> getRules() async {
    final query = _db.select(_db.moneyRules)
      ..where((tbl) => tbl.deletedAt.isNull());
    final results = await query.get();
    return results.map(_mapToModel).toList();
  }

  @override
  Future<MoneyRuleModel?> getRuleById(String id) async {
    final query = _db.select(_db.moneyRules)
      ..where((tbl) => tbl.id.equals(id))
      ..where((tbl) => tbl.deletedAt.isNull());
    final result = await query.getSingleOrNull();
    return result != null ? _mapToModel(result) : null;
  }

  @override
  Future<void> addRule(MoneyRuleModel rule) async {
    await _db.into(_db.moneyRules).insert(_mapToCompanion(rule));
  }

  @override
  Future<void> updateRule(MoneyRuleModel rule) async {
    await _db.update(_db.moneyRules).replace(_mapToCompanion(rule));
  }

  @override
  Future<void> deleteRule(String id) async {
    final rule = await getRuleById(id);
    if (rule != null) {
      final deleted = rule.copyWith(deletedAt: DateTime.now());
      await updateRule(deleted);
    }
  }
}
