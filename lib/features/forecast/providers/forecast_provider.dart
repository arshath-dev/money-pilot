import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../transactions/providers/transactions_provider.dart';
import '../../bills/providers/bills_provider.dart';
import '../../subscriptions/providers/subscriptions_provider.dart';
import '../../pending/providers/pending_payments_provider.dart';
import '../../dashboard/providers/dashboard_provider.dart';

enum ForecastRiskLevel {
  safe,
  watch,
  danger,
}

class ForecastData {
  final double currentAvailableBalance;
  final double expectedIncome;
  final double upcomingBills;
  final double upcomingSubscriptions;
  final double pendingPayables;
  final double projectedFlexibleSpending;
  final double predictedMonthEndBalance;
  final double predictedSavings;
  final double predictedSavingsRate;
  final double dailySafeSpendForecast;
  final ForecastRiskLevel riskLevel;
  final String riskMessage;

  ForecastData({
    required this.currentAvailableBalance,
    required this.expectedIncome,
    required this.upcomingBills,
    required this.upcomingSubscriptions,
    required this.pendingPayables,
    required this.projectedFlexibleSpending,
    required this.predictedMonthEndBalance,
    required this.predictedSavings,
    required this.predictedSavingsRate,
    required this.dailySafeSpendForecast,
    required this.riskLevel,
    required this.riskMessage,
  });
}

final forecastProvider = FutureProvider<ForecastData>((ref) async {
  final currentAvailableBalance = await ref.watch(availableBalanceProvider.future);
  final bills = await ref.watch(billsProvider.future);
  final subs = await ref.watch(subscriptionsProvider.future);
  final pending = await ref.watch(pendingPaymentsProvider.future);
  final txns = await ref.watch(transactionsProvider.future);
  final currentSummary = await ref.watch(currentMonthSummaryProvider.future);

  final now = DateTime.now();
  final endOfMonth = DateTime(now.year, now.month + 1, 0, 23, 59, 59);
  final daysInMonth = endOfMonth.day;
  final daysPassed = now.day;
  final daysRemaining = daysInMonth - daysPassed;

  // Expected Income (Receivables due this month)
  double expectedIncome = 0;
  for (final p in pending) {
    if (p.type == 'receivable' && p.status != 'paid' && p.status != 'settled') {
      if (p.dueDate.year == now.year && p.dueDate.month == now.month || p.dueDate.isBefore(now)) {
        expectedIncome += p.amount;
      }
    }
  }

  // Expected Expenses
  double upcomingBills = 0;
  for (final b in bills) {
    if (b.status != 'paid') {
      if ((b.dueDate.year == now.year && b.dueDate.month == now.month) || b.dueDate.isBefore(now)) {
        upcomingBills += b.amount;
      }
    }
  }

  double upcomingSubscriptions = 0;
  for (final s in subs) {
    if (s.status == 'active') {
      if ((s.nextRenewalDate.year == now.year && s.nextRenewalDate.month == now.month) || s.nextRenewalDate.isBefore(now)) {
        upcomingSubscriptions += s.amount;
      }
    }
  }

  double pendingPayables = 0;
  for (final p in pending) {
    if (p.type == 'payable' && p.status != 'paid' && p.status != 'settled') {
      if ((p.dueDate.year == now.year && p.dueDate.month == now.month) || p.dueDate.isBefore(now)) {
        pendingPayables += p.amount;
      }
    }
  }

  // Projected Flexible Spending
  final flexibleActions = ['normal_expense', 'purchase', 'travel_expense', 'business_expense', 'project_expense'];
  
  double flexSpendThisMonth = 0;
  double flexSpendLast30Days = 0;
  
  final thirtyDaysAgo = now.subtract(const Duration(days: 30));

  for (final t in txns) {
    if (flexibleActions.contains(t.moneyAction)) {
      if (t.spendingNature?.toLowerCase() != 'fixed') { // Must not be fixed
        // This month
        if (t.date.year == now.year && t.date.month == now.month && t.date.isBefore(now)) {
          flexSpendThisMonth += t.amount;
        }
        // Last 30 days
        if (t.date.isAfter(thirtyDaysAgo) && t.date.isBefore(now)) {
          flexSpendLast30Days += t.amount;
        }
      }
    }
  }

  double avgDailyFlex = 0;
  if (daysPassed >= 3) {
    avgDailyFlex = flexSpendThisMonth / daysPassed;
  } else {
    avgDailyFlex = flexSpendLast30Days / 30;
  }
  
  final projectedFlexibleSpending = avgDailyFlex * daysRemaining;

  // Predicted Month-End Balance
  final predictedMonthEndBalance = currentAvailableBalance + expectedIncome - upcomingBills - upcomingSubscriptions - pendingPayables - projectedFlexibleSpending;

  // Predicted Savings (Income so far + Expected Income) - (Expenses so far + Upcoming + Projected)
  final totalPredictedIncome = currentSummary.income + expectedIncome;
  final totalPredictedExpense = currentSummary.expense + upcomingBills + upcomingSubscriptions + pendingPayables + projectedFlexibleSpending;
  final predictedSavings = totalPredictedIncome - totalPredictedExpense;
  final predictedSavingsRate = totalPredictedIncome > 0 ? (predictedSavings / totalPredictedIncome) * 100 : 0.0;

  // Daily Safe Spend Forecast
  final safeSpendForecast = daysRemaining > 0 
      ? (currentAvailableBalance + expectedIncome - upcomingBills - upcomingSubscriptions - pendingPayables) / daysRemaining 
      : currentAvailableBalance;

  // Risk Level Logic
  ForecastRiskLevel riskLevel = ForecastRiskLevel.safe;
  String riskMessage = 'You are on track for a healthy month-end balance.';

  final totalUpcomingObligations = upcomingBills + upcomingSubscriptions + pendingPayables;

  if (predictedMonthEndBalance < 0 || totalUpcomingObligations > currentAvailableBalance + expectedIncome) {
    riskLevel = ForecastRiskLevel.danger;
    riskMessage = 'Danger: Your predicted balance may go negative or obligations exceed available cash.';
  } else if (predictedMonthEndBalance < (currentAvailableBalance * 0.2) || predictedSavingsRate < 10) {
    riskLevel = ForecastRiskLevel.watch;
    riskMessage = 'Watch: Your projected balance is low or savings rate is below target. Flexible spending may be too high.';
  }

  return ForecastData(
    currentAvailableBalance: currentAvailableBalance,
    expectedIncome: expectedIncome,
    upcomingBills: upcomingBills,
    upcomingSubscriptions: upcomingSubscriptions,
    pendingPayables: pendingPayables,
    projectedFlexibleSpending: projectedFlexibleSpending,
    predictedMonthEndBalance: predictedMonthEndBalance,
    predictedSavings: predictedSavings,
    predictedSavingsRate: predictedSavingsRate,
    dailySafeSpendForecast: safeSpendForecast,
    riskLevel: riskLevel,
    riskMessage: riskMessage,
  );
});
