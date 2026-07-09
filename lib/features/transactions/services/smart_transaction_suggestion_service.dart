import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../data/repositories/providers.dart';
import '../models/transaction_suggestion_model.dart';


final smartTransactionSuggestionProvider = Provider<SmartTransactionSuggestionService>((ref) {
  return SmartTransactionSuggestionService(ref);
});

class SmartTransactionSuggestionService {
  final Ref ref;

  SmartTransactionSuggestionService(this.ref);

  Future<TransactionSuggestion?> suggest(String text) async {
    final lower = text.toLowerCase();
    
    // Minimum length for suggestions
    if (lower.length < 3) return null;

    String? moneyAction;
    String? type;
    String? categoryId;
    String? categoryName;
    String? lifeArea;
    String? needWantType;
    String? spendingNature;
    String? accountId;
    String? linkedClientId;
    String? linkedProjectId;
    String? linkedTravelId;
    String? receivedFromName;
    String? paidToName;
    double confidence = 0.0;
    String reason = '';

    // Extract Account if specified ("from HDFC", "to Cash")
    try {
      final accounts = await ref.read(accountRepositoryProvider).getAccounts();
      for (var acc in accounts) {
        if (lower.contains(acc.name.toLowerCase())) {
          accountId = acc.id;
          break;
        }
      }
    } catch (_) {}

    // Rule-based parsing
    if (lower.contains('tea') || lower.contains('snack') || lower.contains('coffee')) {
      type = 'expense';
      moneyAction = 'expense';
      categoryName = 'Tea / Snacks';
      lifeArea = 'Personal';
      needWantType = 'want';
      spendingNature = 'flexible';
      reason = 'Common food/snack pattern';
      confidence = 0.8;
    } else if (lower.contains('food') || lower.contains('lunch') || lower.contains('dinner')) {
      type = 'expense';
      moneyAction = 'expense';
      categoryName = 'Food';
      lifeArea = 'Personal';
      needWantType = 'want';
      spendingNature = 'flexible';
      reason = 'Common food pattern';
      confidence = 0.8;
    } else if (lower.contains('petrol') || lower.contains('fuel') || lower.contains('diesel')) {
      type = 'expense';
      moneyAction = 'expense';
      categoryName = 'Fuel';
      lifeArea = 'Personal';
      needWantType = 'need';
      spendingNature = 'flexible';
      reason = 'Fuel pattern detected';
      confidence = 0.9;
    } else if (lower.contains('netflix') || lower.contains('spotify') || lower.contains('prime') || lower.contains('subscription')) {
      type = 'expense';
      moneyAction = 'subscription_payment';
      categoryName = 'Subscriptions';
      lifeArea = 'Personal';
      needWantType = 'want';
      spendingNature = 'fixed';
      reason = 'Subscription detected';
      confidence = 0.9;
    } else if (lower.contains('domain') || lower.contains('hosting') || lower.contains('aws')) {
      type = 'expense';
      moneyAction = 'expense';
      categoryName = 'Domain / Hosting';
      lifeArea = 'Business';
      needWantType = 'need';
      spendingNature = 'fixed';
      reason = 'Business IT expense';
      confidence = 0.85;
    } else if (lower.contains('rds')) {
      type = 'income';
      moneyAction = 'client_payment';
      lifeArea = 'Business';
      reason = 'Business client pattern';
      confidence = 0.8;
      
      try {
        final clients = await ref.read(clientRepositoryProvider).getClients();
        for (var c in clients) {
          if (c.name.toLowerCase().contains('rds')) {
            linkedClientId = c.id;
            break;
          }
        }
      } catch (_) {}
    } else if (lower.contains('hotel') || lower.contains('bus') || lower.contains('train') || lower.contains('travel') || lower.contains('flight')) {
      type = 'expense';
      moneyAction = 'expense';
      categoryName = 'Travel Expense';
      lifeArea = 'Personal';
      needWantType = 'want';
      spendingNature = 'flexible';
      reason = 'Travel expense detected';
      confidence = 0.8;
    } else if (lower.contains('brokerage') || lower.contains('trading loss') || lower.contains('trading charge')) {
      type = 'expense';
      moneyAction = lower.contains('loss') ? 'trading_loss' : 'expense';
      categoryName = 'Trading Charges';
      lifeArea = 'Trading';
      needWantType = 'need';
      spendingNature = 'flexible';
      reason = 'Trading context detected';
      confidence = 0.8;
    } else if (lower.contains('rahul') || lower.contains('father') || lower.contains('girlfriend') || lower.contains('arun')) {
      final name = _extractName(text, ['rahul', 'father', 'girlfriend', 'arun']);
      if (lower.contains('received') || lower.contains('got') || lower.contains('from')) {
        type = 'income';
        moneyAction = 'income';
        receivedFromName = name;
      } else {
        type = 'expense';
        moneyAction = 'expense';
        paidToName = name;
      }
      reason = 'People money pattern';
      confidence = 0.85;
    }

    if (confidence == 0.0) return null;

    if (categoryName != null) {
      try {
        final categories = await ref.read(categoryRepositoryProvider).getCategories();
        final cat = categories.firstWhere((c) => c.name.toLowerCase() == categoryName!.toLowerCase());
        categoryId = cat.id;
      } catch (_) {}
    }

    return TransactionSuggestion(
      moneyAction: moneyAction,
      type: type,
      categoryId: categoryId,
      categoryName: categoryName,
      lifeArea: lifeArea,
      needWantType: needWantType,
      spendingNature: spendingNature,
      accountId: accountId,
      linkedClientId: linkedClientId,
      linkedProjectId: linkedProjectId,
      linkedTravelId: linkedTravelId,
      receivedFromName: receivedFromName,
      paidToName: paidToName,
      confidence: confidence,
      reason: reason,
    );
  }

  String _extractName(String text, List<String> candidates) {
    final lower = text.toLowerCase();
    for (var cand in candidates) {
      if (lower.contains(cand)) {
        final idx = lower.indexOf(cand);
        // capitalize first letter
        final matched = text.substring(idx, idx + cand.length);
        if (matched.isEmpty) return matched;
        return matched[0].toUpperCase() + matched.substring(1).toLowerCase();
      }
    }
    return '';
  }
}
