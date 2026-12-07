import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../data/repositories/providers.dart';
import '../models/parsed_transaction_draft.dart';
import '../../ai/providers/ai_provider.dart';
import '../../ai/providers/ai_settings_provider.dart';
import '../models/transaction_suggestion_model.dart';
import '../models/money_action_config.dart';

final smartTransactionSuggestionProvider = Provider<SmartTransactionSuggestionService>((ref) {
  return SmartTransactionSuggestionService(ref);
});

class SmartTransactionSuggestionService {
  final Ref ref;

  SmartTransactionSuggestionService(this.ref);

  Future<TransactionSuggestion> suggest(String title) async {
    final draft = await parse(title, useGeminiFallback: false);
    return TransactionSuggestion(
      moneyAction: draft.moneyAction,
      type: draft.type,
      categoryId: draft.categoryId,
      categoryName: null,
      lifeArea: draft.lifeArea,
      needWantType: draft.needWantType,
      spendingNature: draft.spendingNature,
      accountId: draft.accountId,
      linkedClientId: draft.linkedClientId,
      linkedProjectId: draft.linkedProjectId,
      linkedTravelId: draft.linkedTravelId,
      receivedFromName: draft.receivedFromName,
      paidToName: draft.paidToName,
      confidence: draft.confidence,
      reason: 'Based on your input',
    );
  }

  Future<ParsedTransactionDraft> parse(String text, {bool useGeminiFallback = false}) async {
    final lower = text.toLowerCase().trim();
    if (lower.isEmpty) {
      return ParsedTransactionDraft(
        missingFields: ['amount', 'title', 'type', 'moneyAction', 'date'],
      );
    }

    double amount = 0.0;
    String title = text;
    String type = 'expense';
    String moneyAction = 'normal_expense';
    String? accountId;
    String? toAccountId;
    String? categoryId;
    String? lifeArea;
    String? needWantType;
    String? spendingNature;
    String? receivedFromName;
    String? receivedFromType;
    String? paidToName;
    String? paidToType;
    String? peopleMoneyNature;
    String? repaymentStatus;
    String? linkedClientId;
    String? linkedProjectId;
    double confidence = 0.5;

    // 1. Extract Amount
    final amountRegex = RegExp(r'(?:rs\.?|inr|₹|\$)?\s?(\d+(?:\.\d{1,2})?)', caseSensitive: false);
    final amountMatch = amountRegex.firstMatch(lower);
    if (amountMatch != null) {
      amount = double.tryParse(amountMatch.group(1) ?? '0') ?? 0.0;
      title = text.replaceFirst(amountMatch.group(0)!, '').trim();
    }

    // 2. Identify Type and Money Action
    final incomeWords = ['received', 'got', 'earned', 'paid me', 'credited'];
    final expenseWords = ['paid', 'spent', 'bought', 'gave', 'repaid'];
    final transferWords = ['transferred', 'moved', 'from account to'];
    
    bool isIncome = incomeWords.any((w) => lower.contains(w));
    bool isExpense = expenseWords.any((w) => lower.contains(w));
    bool isTransfer = transferWords.any((w) => lower.contains(w));

    if (isTransfer) {
      type = 'transfer';
      moneyAction = 'transfer';
      confidence = 0.7;
    } else if (isIncome && !isExpense) {
      type = 'income';
      moneyAction = 'normal_income';
      confidence = 0.7;
    } else if (isExpense) {
      type = 'expense';
      moneyAction = 'normal_expense';
      confidence = 0.7;
    }

    // 3. People Money Rules
    if (lower.contains('borrowed') || lower.contains('lent') || lower.contains('owes me') || lower.contains('paid back') || lower.contains('father') || lower.contains('rahul') || lower.contains('arun')) {
      final name = _extractName(lower, ['rahul', 'father', 'arun', 'girlfriend', 'friend']);
      
      if (lower.contains('owes me')) {
        // Pending Receivable - not a direct transaction unless specified
        type = 'income'; 
        confidence = 0.3; 
        moneyAction = 'income';
      } else if (lower.contains('borrowed from')) {
        type = 'income';
        moneyAction = 'income';
        receivedFromName = name;
        peopleMoneyNature = 'borrowed';
        repaymentStatus = 'repayable';
        confidence = 0.9;
      } else if (lower.contains('paid back to') || (lower.contains('repaid') && lower.contains('to'))) {
        type = 'expense';
        moneyAction = 'expense';
        paidToName = name;
        peopleMoneyNature = 'repayment_paid';
        confidence = 0.9;
      } else if (lower.contains('gave') && lower.contains('to')) {
        type = 'expense';
        moneyAction = 'expense';
        paidToName = name;
        peopleMoneyNature = 'temporary_help';
        repaymentStatus = lower.contains('lent') || lower.contains('owes') ? 'repayable' : 'uncertain';
        confidence = 0.8;
      } else if (isIncome && lower.contains('from')) {
        type = 'income';
        moneyAction = 'income';
        receivedFromName = name;
        receivedFromType = name.toLowerCase() == 'father' ? 'father' : 'friend';
        peopleMoneyNature = 'support';
        repaymentStatus = (lower.contains('gift') || lower.contains('support')) ? 'not_required' : 'uncertain';
        confidence = 0.8;
      }
    }

    // 4. Business / Clients / Projects
    if (lower.contains('rds') || lower.contains('baji footwear')) {
      final clientName = lower.contains('rds') ? 'RDS' : 'Baji Footwear';
      try {
        final clients = await ref.read(clientRepositoryProvider).getClients();
        for (var c in clients) {
          if (c.name.toLowerCase().contains(clientName.toLowerCase())) {
            linkedClientId = c.id;
            break;
          }
        }
      } catch (_) {}

      if (lower.contains('project') || lower.contains('crm')) {
        try {
          final projects = await ref.read(projectRepositoryProvider).getProjects();
          for (var p in projects) {
            if (p.title.toLowerCase().contains('crm') && p.clientId == linkedClientId) {
              linkedProjectId = p.id;
              break;
            }
          }
        } catch (_) {}
      }

      if (isIncome || lower.contains('advance')) {
        type = 'income';
        moneyAction = 'client_payment';
        lifeArea = 'Business';
        confidence = 0.9;
      } else if (isExpense || lower.contains('meeting')) {
        type = 'expense';
        moneyAction = 'business_expense';
        lifeArea = 'Business';
        confidence = 0.9;
      }
    }

    // 5. Subscription Words
    if (lower.contains('netflix') || lower.contains('prime') || lower.contains('spotify') || lower.contains('chatgpt')) {
      type = 'expense';
      moneyAction = 'subscription_payment';
      lifeArea = 'Personal';
      needWantType = 'want';
      spendingNature = 'fixed';
      confidence = 0.9;
    }

    // 6. Travel Words
    if (lower.contains('hotel') || lower.contains('bus') || lower.contains('train') || lower.contains('flight') || lower.contains('trip') || lower.contains('kerala')) {
      type = 'expense';
      moneyAction = 'expense';
      lifeArea = 'Personal';
      needWantType = 'want';
      spendingNature = 'flexible';
      confidence = 0.85;
    }

    // 7. Trading Words
    if (lower.contains('brokerage') || lower.contains('profit') || lower.contains('loss') || lower.contains('trading')) {
      if (lower.contains('profit')) {
        type = 'income';
        moneyAction = 'trading_profit';
      } else {
        type = 'expense';
        moneyAction = lower.contains('loss') ? 'trading_loss' : 'expense';
      }
      lifeArea = 'Trading';
      confidence = 0.85;
    }

    // 8. General common patterns
    if (lower.contains('tea') || lower.contains('snack') || lower.contains('coffee')) {
      type = 'expense';
      moneyAction = 'expense';
      lifeArea = 'Personal';
      needWantType = 'want';
      spendingNature = 'flexible';
      confidence = 0.9;
      title = 'Tea / Snacks';
    }

    // 9. Extract Account IDs
    try {
      final accounts = await ref.read(accountRepositoryProvider).getAccounts();
      if (isTransfer) {
        // Simple logic for "from X to Y"
        for (var acc in accounts) {
          if (lower.contains('from ${acc.name.toLowerCase()}')) accountId = acc.id;
          if (lower.contains('to ${acc.name.toLowerCase()}')) toAccountId = acc.id;
        }
      } else {
        for (var acc in accounts) {
          if (lower.contains(acc.name.toLowerCase())) {
            accountId = acc.id;
            break;
          }
        }
      }
    } catch (_) {}

    // Cleanup title somewhat
    title = title.replaceAll(RegExp(r'\b(from|to|for|paid|spent|got|received)\b', caseSensitive: false), '').trim();
    title = title.replaceAll(RegExp(r'\s+'), ' ');
    if (title.isEmpty) title = text;

    // Check Gemini fallback if confidence is low
    if (useGeminiFallback && confidence < 0.6) {
      final settings = ref.read(aiSettingsProvider).value;
      if (settings != null && settings.isEnabled && settings.apiKey != null && settings.apiKey!.isNotEmpty) {
        try {
          final ai = ref.read(aiProviderProvider);
          final aiResult = await ai.parseVoiceCommand(voiceText: text, apiKey: settings.apiKey!, modelId: settings.modelId);
          if (aiResult.isNotEmpty) {
            // Merge results
            amount = aiResult['amount'] ?? amount;
            type = aiResult['type'] ?? type;
            title = aiResult['title'] ?? title;
            confidence = 0.8;
            return _buildDraft(
              amount: amount, type: type, moneyAction: aiResult['moneyAction'] ?? moneyAction,
              title: title, accountId: accountId, toAccountId: toAccountId,
              categoryId: categoryId, lifeArea: lifeArea, needWantType: needWantType, spendingNature: spendingNature,
              receivedFromName: receivedFromName, receivedFromType: receivedFromType, paidToName: paidToName, paidToType: paidToType,
              peopleMoneyNature: peopleMoneyNature, repaymentStatus: repaymentStatus, linkedClientId: linkedClientId, linkedProjectId: linkedProjectId,
              confidence: confidence, source: 'gemini'
            );
          }
        } catch (_) {}
      }
    }

    return _buildDraft(
      amount: amount, type: type, moneyAction: moneyAction,
      title: title, accountId: accountId, toAccountId: toAccountId,
      categoryId: categoryId, lifeArea: lifeArea, needWantType: needWantType, spendingNature: spendingNature,
      receivedFromName: receivedFromName, receivedFromType: receivedFromType, paidToName: paidToName, paidToType: paidToType,
      peopleMoneyNature: peopleMoneyNature, repaymentStatus: repaymentStatus, linkedClientId: linkedClientId, linkedProjectId: linkedProjectId,
      confidence: confidence, source: 'local'
    );
  }

  String _extractName(String text, List<String> candidates) {
    for (var cand in candidates) {
      if (text.contains(cand)) {
        return cand[0].toUpperCase() + cand.substring(1);
      }
    }
    return '';
  }

  ParsedTransactionDraft _buildDraft({
    required double amount, required String type, required String moneyAction, required String title,
    String? accountId, String? toAccountId, String? categoryId, String? lifeArea, String? needWantType, String? spendingNature,
    String? receivedFromName, String? receivedFromType, String? paidToName, String? paidToType, String? peopleMoneyNature, String? repaymentStatus,
    String? linkedClientId, String? linkedProjectId, required double confidence, required String source
  }) {
    // The rules (and the AI) can name a plain 'income', 'expense' or
    // 'transfer', which is not a real action: summaries would then count a
    // transfer or money received as spending. Save a real action instead.
    final config = MoneyActionConfig.getActionById(moneyAction);
    if (config != null) {
      type = config.type;
    } else if (type == 'income' || type == 'expense' || type == 'transfer') {
      moneyAction = type == 'income' ? 'normal_income' : (type == 'transfer' ? 'normal_transfer' : 'normal_expense');
    }

    List<String> missing = [];
    if (amount <= 0) missing.add('amount');
    if (title.isEmpty) missing.add('title');
    if (type.isEmpty) missing.add('type');
    if (moneyAction.isEmpty) missing.add('moneyAction');
    
    if (type == 'transfer') {
      if (accountId == null) missing.add('accountId');
      if (toAccountId == null) missing.add('toAccountId');
    } else {
      if (accountId == null) missing.add('accountId');
      
      // People money
      if (type == 'income' && (receivedFromName != null || peopleMoneyNature != null)) {
        if (receivedFromName == null || receivedFromName.isEmpty) missing.add('receivedFromName');
      }
      if (type == 'expense' && (paidToName != null || peopleMoneyNature != null)) {
        if (paidToName == null || paidToName.isEmpty) missing.add('paidToName');
      }
    }

    return ParsedTransactionDraft(
      title: title,
      amount: amount,
      type: type,
      moneyAction: moneyAction,
      accountId: accountId,
      toAccountId: toAccountId,
      categoryId: categoryId,
      lifeArea: lifeArea,
      needWantType: needWantType,
      spendingNature: spendingNature,
      receivedFromName: receivedFromName,
      receivedFromType: receivedFromType,
      paidToName: paidToName,
      paidToType: paidToType,
      peopleMoneyNature: peopleMoneyNature,
      repaymentStatus: repaymentStatus,
      linkedClientId: linkedClientId,
      linkedProjectId: linkedProjectId,
      confidence: confidence,
      missingFields: missing,
      parserSource: source,
      date: DateTime.now(),
    );
  }
}
