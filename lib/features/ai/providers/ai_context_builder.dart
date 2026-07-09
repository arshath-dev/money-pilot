import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../dashboard/providers/dashboard_provider.dart';
import '../../forecast/providers/forecast_provider.dart';
import '../../business/providers/business_analytics_provider.dart';
import '../../transactions/providers/transactions_provider.dart';
import '../../categories/providers/categories_provider.dart';
import '../../pending/providers/pending_payments_provider.dart';
import '../../ai/providers/ai_settings_provider.dart';

// Additional imports that likely exist based on directory structure
import '../../bills/providers/bills_provider.dart';
import '../../subscriptions/providers/subscriptions_provider.dart';
import '../../goals/providers/goals_provider.dart';
import '../../business/providers/clients_provider.dart';
import '../../business/providers/projects_provider.dart';

class AiContextBuilder {
  static Future<Map<String, dynamic>> buildContext(WidgetRef ref, {AiContextMode? modeOverride, int? txLimitOverride}) async {
    final settingsAsync = ref.read(aiSettingsProvider);
    final settings = settingsAsync.value;
    
    // Default mode if settings aren't fully loaded
    final mode = modeOverride ?? settings?.mode ?? AiContextMode.safeSummary;
    final txLimit = txLimitOverride ?? settings?.transactionLimit ?? 500;
    final includeNotes = settings?.includeNotes ?? true;
    final includeContacts = settings?.includeContactDetails ?? true;

    if (mode == AiContextMode.safeSummary) {
      return await _buildSafeSummary(ref);
    } else {
      return await _buildFullData(ref, txLimit, includeNotes, includeContacts);
    }
  }

  static Future<Map<String, dynamic>> _buildSafeSummary(WidgetRef ref) async {
    final dashboard = await ref.read(currentMonthSummaryProvider.future);
    final forecast = await ref.read(forecastProvider.future);
    final business = await ref.read(businessAnalyticsProvider.future);
    final txns = await ref.read(transactionsProvider.future);
    final categories = await ref.read(categoriesProvider.future);
    final pending = await ref.read(pendingPaymentsProvider.future);

    final now = DateTime.now();

    Map<String, double> categoryTotals = {};
    Map<String, double> lifeAreaTotals = {};
    Map<String, double> nwwgTotals = {'need': 0, 'want': 0, 'waste': 0, 'growth': 0};
    double pendingPayablesTotal = 0;
    double pendingReceivablesTotal = 0;

    for (final t in txns) {
      if (t.date.year == now.year && t.date.month == now.month) {
        if (t.type == 'expense') {
          if (t.categoryId != null) {
            try {
              final cat = categories.firstWhere((c) => c.id == t.categoryId);
              categoryTotals[cat.name] = (categoryTotals[cat.name] ?? 0) + t.amount;
            } catch (_) {
              categoryTotals['Uncategorized'] = (categoryTotals['Uncategorized'] ?? 0) + t.amount;
            }
          } else {
            categoryTotals['Uncategorized'] = (categoryTotals['Uncategorized'] ?? 0) + t.amount;
          }

          final la = t.lifeArea ?? 'Uncategorized';
          lifeAreaTotals[la] = (lifeAreaTotals[la] ?? 0) + t.amount;

          final nw = t.needWantType?.toLowerCase() ?? 'unknown';
          if (nwwgTotals.containsKey(nw)) {
            nwwgTotals[nw] = nwwgTotals[nw]! + t.amount;
          }
        }
      }
    }

    for (final p in pending) {
      if (p.status != 'paid' && p.status != 'settled') {
        if (p.type == 'payable') {
          pendingPayablesTotal += p.amount;
        } else {
          pendingReceivablesTotal += p.amount;
        }
      }
    }

    return {
      'mode': 'safeSummary',
      'month': 'current',
      'income_total': dashboard.income,
      'expense_total': dashboard.expense,
      'categories': categoryTotals,
      'life_areas': lifeAreaTotals,
      'need_want_waste_growth': nwwgTotals,
      'pending_receivables_total': pendingReceivablesTotal,
      'pending_payables_total': pendingPayablesTotal,
      'forecast_predicted_balance': forecast.predictedMonthEndBalance,
      'daily_safe_spend': forecast.dailySafeSpendForecast,
      'business_profit_total': business.monthlyProfit,
    };
  }

  static Future<Map<String, dynamic>> _buildFullData(WidgetRef ref, int txLimit, bool includeNotes, bool includeContacts) async {
    final Map<String, dynamic> context = {'mode': 'fullData'};

    // 1. Summary
    context['summary'] = await _buildSafeSummary(ref);

    // 2. Fetch all collections safely
    final accounts = await _safeRead(ref, accountsProvider);
    final categories = await _safeRead(ref, categoriesProvider);
    final txns = await _safeRead(ref, transactionsProvider);
    final bills = await _safeRead(ref, billsProvider);
    final subscriptions = await _safeRead(ref, subscriptionsProvider);
    final pending = await _safeRead(ref, pendingPaymentsProvider);
    final clients = await _safeRead(ref, clientsProvider);
    final projects = await _safeRead(ref, projectsProvider);
    final goals = await _safeRead(ref, goalsProvider);

    // Accounts
    if (accounts != null) {
      context['accounts'] = (accounts as List).map((a) => {
        'id': a.id,
        'name': a.name,
        'type': a.type,
        'openingBalance': a.openingBalance,
        'currentBalance': a.currentBalance,
      }).toList();
    }

    // Categories
    if (categories != null) {
      context['categories'] = (categories as List).map((c) => {
        'id': c.id,
        'name': c.name,
        'type': c.type,
      }).toList();
    }

    // Transactions (Limited)
    if (txns != null) {
      var allTxns = List.from(txns as List);
      allTxns.sort((a, b) => b.date.compareTo(a.date)); // newest first
      if (txLimit > 0 && allTxns.length > txLimit) {
        allTxns = allTxns.sublist(0, txLimit);
      }
      
      context['transactions'] = allTxns.map((t) {
        final map = {
          'id': t.id,
          'title': t.title,
          'amount': t.amount,
          'type': t.type,
          'moneyAction': t.moneyAction,
          'date': t.date.toIso8601String(),
          'categoryId': t.categoryId,
          'lifeArea': t.lifeArea,
          'needWantType': t.needWantType,
          'spendingNature': t.spendingNature,
          'linkedBillId': t.linkedBillId,
          'linkedSubscriptionId': t.linkedSubscriptionId,
          'linkedPendingPaymentId': t.linkedPendingPaymentId,
          'linkedClientId': t.linkedClientId,
          'linkedProjectId': t.linkedProjectId,
          'receivedFromName': t.receivedFromName,
          'receivedFromType': t.receivedFromType,
          'paidToName': t.paidToName,
          'paidToType': t.paidToType,
          'peopleMoneyNature': t.peopleMoneyNature,
          'repaymentStatus': t.repaymentStatus,
        };
        if (includeNotes && t.note != null && t.note!.isNotEmpty) {
          map['note'] = t.note;
        }
        return map;
      }).toList();
    }

    // Bills
    if (bills != null) {
      context['bills'] = (bills as List).map((b) => {
        'id': b.id,
        'name': b.name,
        'amount': b.amount,
        'dueDate': b.dueDate.toIso8601String(),
        'status': b.status,
      }).toList();
    }

    // Subscriptions
    if (subscriptions != null) {
      context['subscriptions'] = (subscriptions as List).map((s) => {
        'id': s.id,
        'name': s.name,
        'amount': s.amount,
        'nextRenewalDate': s.nextRenewalDate.toIso8601String(),
        'status': s.status,
        'billingCycle': s.billingCycle,
      }).toList();
    }

    // Pending
    if (pending != null) {
      context['pendingPayments'] = (pending as List).map((p) => {
        'id': p.id,
        'personOrClient': p.personOrClient,
        'amount': p.amount,
        'type': p.type,
        'dueDate': p.dueDate.toIso8601String(),
        'status': p.status,
      }).toList();
    }
    
    // Clients
    if (clients != null) {
      context['clients'] = (clients as List).map((c) {
        final map = {
          'id': c.id,
          'name': c.name,
          'companyName': c.companyName,
          'status': c.status,
        };
        if (includeContacts) {
          map['email'] = c.email;
          map['phone'] = c.phone;
          map['note'] = c.note;
        }
        return map;
      }).toList();
    }

    // Projects
    if (projects != null) {
      context['projects'] = (projects as List).map((p) {
        final map = {
          'id': p.id,
          'title': p.title,
          'clientId': p.clientId,
          'budgetAmount': p.budgetAmount,
          'status': p.status,
        };
        if (includeContacts) {
          map['note'] = p.note;
        }
        return map;
      }).toList();
    }

    // Goals
    if (goals != null) {
      context['goals'] = (goals as List).map((g) => {
        'id': g.id,
        'name': g.name,
        'targetAmount': g.targetAmount,
        'currentAmount': g.currentAmount,
        'targetDate': g.targetDate.toIso8601String(),
      }).toList();
    }

    return context;
  }

  static Future<dynamic> _safeRead(WidgetRef ref, FutureProvider provider) async {
    try {
      return await ref.read(provider.future);
    } catch (e) {
      return null;
    }
  }
}
