import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/models/money_rule_model.dart';
import '../../data/repositories/providers.dart';

class MoneyRuleSuggestion {
  final String ruleName;
  final String? categoryId;
  final String? moneyAction;
  final String? lifeArea;
  final String? needWantType;
  final String? spendingNature;
  final String? accountId;

  MoneyRuleSuggestion({
    required this.ruleName,
    this.categoryId,
    this.moneyAction,
    this.lifeArea,
    this.needWantType,
    this.spendingNature,
    this.accountId,
  });
}

final moneyRulesServiceProvider = Provider<MoneyRulesService>((ref) {
  return MoneyRulesService(ref);
});

// A provider to quickly fetch all active rules
final activeMoneyRulesProvider = FutureProvider<List<MoneyRuleModel>>((ref) async {
  final repo = ref.watch(moneyRulesRepositoryProvider);
  final allRules = await repo.getRules();
  return allRules.where((r) => r.isActive).toList();
});

class MoneyRulesService {
  final Ref _ref;

  MoneyRulesService(this._ref);

  /// Evaluates the title against active rules and returns a suggestion if a match is found.
  Future<MoneyRuleSuggestion?> evaluateTitle(String title) async {
    if (title.isEmpty) return null;

    final rules = await _ref.read(activeMoneyRulesProvider.future);
    if (rules.isEmpty) return null;

    final lowerTitle = title.toLowerCase();

    final matches = <MoneyRuleModel>[];

    for (final rule in rules) {
      final ruleText = rule.matchText.toLowerCase();
      bool isMatch = false;

      switch (rule.matchType) {
        case 'exact':
          isMatch = lowerTitle == ruleText;
          break;
        case 'startsWith':
          isMatch = lowerTitle.startsWith(ruleText);
          break;
        case 'contains':
          isMatch = lowerTitle.contains(ruleText);
          break;
      }

      if (isMatch) {
        matches.add(rule);
      }
    }

    if (matches.isEmpty) return null;

    // Sort matches by priority logic:
    // 1. exact match
    // 2. startsWith
    // 3. contains
    // 4. higher priority (integer)
    // 5. longer matchText
    matches.sort((a, b) {
      // Rule type weight
      int getWeight(String type) {
        if (type == 'exact') return 3;
        if (type == 'startsWith') return 2;
        if (type == 'contains') return 1;
        return 0;
      }

      final wA = getWeight(a.matchType);
      final wB = getWeight(b.matchType);

      if (wA != wB) {
        return wB.compareTo(wA); // higher weight first
      }

      if (a.priority != b.priority) {
        return b.priority.compareTo(a.priority); // higher priority first
      }

      // Longer matchText first
      return b.matchText.length.compareTo(a.matchText.length);
    });

    final bestMatch = matches.first;

    return MoneyRuleSuggestion(
      ruleName: bestMatch.name,
      categoryId: bestMatch.applyCategoryId,
      moneyAction: bestMatch.applyMoneyAction,
      lifeArea: bestMatch.applyLifeArea,
      needWantType: bestMatch.applyNeedWantType,
      spendingNature: bestMatch.applySpendingNature,
      accountId: bestMatch.applyAccountId,
    );
  }
}
