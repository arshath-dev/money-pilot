import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../transactions/providers/transactions_provider.dart';
import '../../categories/providers/categories_provider.dart';
import '../../life_areas/providers/life_areas_provider.dart';
import '../../../data/models/life_area_model.dart';
import '../../../core/utils/spending_nature.dart';

enum AnalyticsRange {
  thisWeek,
  thisMonth,
  thisYear,
  allTime,
  custom,
}

final analyticsRangeProvider = StateProvider<AnalyticsRange>((ref) => AnalyticsRange.thisMonth);

class AnalyticsData {
  final double totalIncome;
  final double totalExpense;
  final double saved;
  final double savingsRate;
  
  final Map<String, double> needWantWaste;
  final Map<String, double> fixedFlexible;
  final Map<String, double> lifeAreas;
  final Map<String, double> categoryBreakdown;
  
  final double businessProfit;
  final double tradingNetPnl;
  final double travelSpending;
  
  final double pendingReceivables;
  final double pendingPayables;

  AnalyticsData({
    required this.totalIncome,
    required this.totalExpense,
    required this.saved,
    required this.savingsRate,
    required this.needWantWaste,
    required this.fixedFlexible,
    required this.lifeAreas,
    required this.categoryBreakdown,
    required this.businessProfit,
    required this.tradingNetPnl,
    required this.travelSpending,
    required this.pendingReceivables,
    required this.pendingPayables,
  });
}

final analyticsProvider = FutureProvider<AnalyticsData>((ref) async {
  final txns = await ref.watch(transactionsProvider.future);
  final categories = await ref.watch(categoriesProvider.future);
  final lifeAreasList = await ref.watch(lifeAreasProvider.future).catchError((_) => <LifeAreaModel>[]);
  final range = ref.watch(analyticsRangeProvider);

  final categoryMap = {for (var c in categories) c.id: c.name};
  final lifeAreaMap = {for (var la in lifeAreasList) la.id: la.name};

  double income = 0;
  double expense = 0;
  
  final Map<String, double> needWantWaste = {'need': 0, 'want': 0, 'waste': 0};
  final Map<String, double> fixedFlexible = {SpendingNature.fixed: 0, SpendingNature.flexible: 0};
  final Map<String, double> lifeAreas = {};
  final Map<String, double> categoryBreakdown = {};

  double businessIncome = 0;
  double businessExpense = 0;
  double tradingProfit = 0;
  double tradingLoss = 0;
  double tradingCharges = 0;
  double travelExpense = 0;

  // We are not storing true pending state here right now, but if we did, we'd sum unpaid receivables/payables.
  double pendingReceivables = 0;
  double pendingPayables = 0;

  final now = DateTime.now();

  bool isDateInRange(DateTime date) {
    if (range == AnalyticsRange.allTime) return true;
    
    if (range == AnalyticsRange.thisWeek) {
      // Monday 00:00 up to next Monday 00:00 (the old version kept the
      // current time of day, pulling in last Sunday evening).
      final weekStart = DateTime(now.year, now.month, now.day - (now.weekday - 1));
      final nextWeekStart = DateTime(weekStart.year, weekStart.month, weekStart.day + 7);
      return !date.isBefore(weekStart) && date.isBefore(nextWeekStart);
    }
    if (range == AnalyticsRange.thisMonth) {
      return date.year == now.year && date.month == now.month;
    }
    if (range == AnalyticsRange.thisYear) {
      return date.year == now.year;
    }
    return true; // custom fallback
  }

  final incomeActions = [
    'normal_income', 'client_payment', 'trading_profit', 'investment_return',
    'travel_refund', 'travel_split_received', 'cash_adjustment_income'
  ];
  
  final expenseActions = [
    'normal_expense', 'purchase', 'bill_payment', 'subscription_payment',
    'trading_loss', 'trading_charges', 'travel_expense', 'travel_booking',
    'travel_split_paid', 'cash_adjustment_expense', 'business_expense', 'project_expense'
  ];

  for (final t in txns) {
    if (!isDateInRange(t.date)) continue;

    if (expenseActions.contains(t.moneyAction)) {
      expense += t.amount;
      
      final nww = t.needWantType?.toLowerCase();
      if (nww != null && needWantWaste.containsKey(nww)) {
        needWantWaste[nww] = (needWantWaste[nww] ?? 0) + t.amount;
      }
      
      final nature = normalizeSpendingNature(t.spendingNature);
      if (nature != null) {
        fixedFlexible[nature] = (fixedFlexible[nature] ?? 0) + t.amount;
      }

      final la = t.lifeArea;
      if (la != null && la.isNotEmpty) {
        final laName = lifeAreaMap[la] ?? 'Unknown Area';
        lifeAreas[laName] = (lifeAreas[laName] ?? 0) + t.amount;
      }
      
      final catId = t.categoryId;
      if (catId != null && catId.isNotEmpty) {
        final catName = categoryMap[catId] ?? 'Unknown Category';
        categoryBreakdown[catName] = (categoryBreakdown[catName] ?? 0) + t.amount;
      }
      
      if (t.moneyAction == 'business_expense' || t.moneyAction == 'project_expense') {
        businessExpense += t.amount;
      }
      if (t.moneyAction == 'trading_loss') tradingLoss += t.amount;
      if (t.moneyAction == 'trading_charges') tradingCharges += t.amount;
      if (t.moneyAction == 'travel_expense' || t.moneyAction == 'travel_booking') travelExpense += t.amount;
      
    } else if (incomeActions.contains(t.moneyAction)) {
      income += t.amount;
      
      if (t.moneyAction == 'client_payment') {
        businessIncome += t.amount;
      }
      if (t.moneyAction == 'trading_profit') tradingProfit += t.amount;
    }
  }

  double saved = income - expense;
  double savingsRate = 0;
  if (income > 0) {
    savingsRate = (saved / income) * 100;
  }

  return AnalyticsData(
    totalIncome: income,
    totalExpense: expense,
    saved: saved,
    savingsRate: savingsRate < 0 ? 0 : savingsRate,
    needWantWaste: needWantWaste,
    fixedFlexible: fixedFlexible,
    lifeAreas: lifeAreas,
    categoryBreakdown: categoryBreakdown,
    businessProfit: businessIncome - businessExpense,
    tradingNetPnl: tradingProfit - tradingLoss - tradingCharges,
    travelSpending: travelExpense,
    pendingReceivables: pendingReceivables,
    pendingPayables: pendingPayables,
  );
});
