
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../dashboard/providers/dashboard_provider.dart';
import '../../forecast/providers/forecast_provider.dart';
import '../../business/providers/business_analytics_provider.dart';
import '../../transactions/providers/transactions_provider.dart';
import '../../categories/providers/categories_provider.dart';
import '../../pending/providers/pending_payments_provider.dart';

class AiContextBuilder {
  static Future<Map<String, dynamic>> buildContext(WidgetRef ref) async {
    final dashboard = await ref.read(currentMonthSummaryProvider.future);
    final forecast = await ref.read(forecastProvider.future);
    final business = await ref.read(businessAnalyticsProvider.future);
    final txns = await ref.read(transactionsProvider.future);
    final categories = await ref.read(categoriesProvider.future);
    final pending = await ref.read(pendingPaymentsProvider.future);

    final now = DateTime.now();

    // Aggregations
    Map<String, double> categoryTotals = {};
    Map<String, double> lifeAreaTotals = {};
    Map<String, double> nwwgTotals = {'need': 0, 'want': 0, 'waste': 0, 'growth': 0};
    double pendingPayablesTotal = 0;
    double pendingReceivablesTotal = 0;

    for (final t in txns) {
      if (t.date.year == now.year && t.date.month == now.month) {
        if (t.type == 'expense') {
          // Category
          if (t.categoryId != null) {
            final cat = categories.firstWhere((c) => c.id == t.categoryId, orElse: () => categories.first);
            categoryTotals[cat.name] = (categoryTotals[cat.name] ?? 0) + t.amount;
          } else {
            categoryTotals['Uncategorized'] = (categoryTotals['Uncategorized'] ?? 0) + t.amount;
          }

          // Life Area
          final la = t.lifeArea ?? 'Uncategorized';
          lifeAreaTotals[la] = (lifeAreaTotals[la] ?? 0) + t.amount;

          // Need/Want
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
}
