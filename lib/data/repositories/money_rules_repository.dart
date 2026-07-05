import '../models/money_rule_model.dart';

abstract class MoneyRulesRepository {
  Future<List<MoneyRuleModel>> getRules();
  Future<MoneyRuleModel?> getRuleById(String id);
  Future<void> addRule(MoneyRuleModel rule);
  Future<void> updateRule(MoneyRuleModel rule);
  Future<void> deleteRule(String id);
}
