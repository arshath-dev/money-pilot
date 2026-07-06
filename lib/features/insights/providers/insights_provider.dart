import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../transactions/providers/transactions_provider.dart';
import '../../bills/providers/bills_provider.dart';
import '../../subscriptions/providers/subscriptions_provider.dart';
import '../../pending/providers/pending_payments_provider.dart';
import '../../goals/providers/goals_provider.dart';
import '../../dashboard/providers/dashboard_provider.dart';
import '../../../data/repositories/providers.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../core/constants/money_action.dart';

enum InsightSeverity {
  good,
  neutral,
  warning,
  danger,
}

class InsightCardData {
  final String id;
  final String title;
  final String message;
  final double? amount;
  final double? percentage;
  final InsightSeverity severity;
  final String? actionLabel;
  final String? actionRoute;
  final DateTime createdAt;
  final IconData icon;

  InsightCardData({
    required this.id,
    required this.title,
    required this.message,
    this.amount,
    this.percentage,
    required this.severity,
    this.actionLabel,
    this.actionRoute,
    required this.createdAt,
    required this.icon,
  });
}

final insightsProvider = FutureProvider<List<InsightCardData>>((ref) async {
  final txns = await ref.watch(transactionsProvider.future);
  final bills = await ref.watch(billsProvider.future);
  final subs = await ref.watch(subscriptionsProvider.future);
  final pending = await ref.watch(pendingPaymentsProvider.future);
  final travelRepo = ref.watch(travelRepositoryProvider);
  final travels = await travelRepo.getTravels();
  final goals = await ref.watch(goalsProvider.future);
  final currentSummary = await ref.watch(currentMonthSummaryProvider.future);
  final safeSpend = await ref.watch(dailySafeSpendProvider.future);

  final List<InsightCardData> insights = [];
  final now = DateTime.now();

  // 1. High Waste Warning
  double totalExpense = 0;
  double wasteSpending = 0;
  for (final t in txns) {
    if (t.date.year == now.year && t.date.month == now.month) {
      final action = MoneyAction.values.firstWhere((e) => e.name == t.moneyAction, orElse: () => MoneyAction.normal_expense);
      if (action.countsAsMonthlyExpense) {
        totalExpense += t.amount;
        if (t.needWantType?.toLowerCase() == 'waste') {
          wasteSpending += t.amount;
        }
      }
    }
  }

  if (totalExpense > 0 && wasteSpending > 0) {
    final wastePct = (wasteSpending / totalExpense) * 100;
    if (wastePct > 15) {
      insights.add(InsightCardData(
        id: const Uuid().v4(),
        title: 'High Waste Warning',
        message: 'Your waste spending is ${wastePct.toStringAsFixed(1)}% of total expenses. Consider reviewing your flexible spends.',
        amount: wasteSpending,
        percentage: wastePct,
        severity: InsightSeverity.danger,
        actionLabel: 'Review Waste',
        actionRoute: '/transactions', // In future we can add ?filter=waste
        createdAt: now,
        icon: Icons.delete_outline,
      ));
    }
  }

  // 2. Upcoming Subscription Renewals
  final upcomingSubs = subs.where((s) => s.status == 'active' && s.nextRenewalDate.isAfter(now) && s.nextRenewalDate.difference(now).inDays <= 7).toList();
  if (upcomingSubs.isNotEmpty) {
    final totalSubCost = upcomingSubs.fold<double>(0.0, (sum, s) => sum + s.amount);
    insights.add(InsightCardData(
      id: const Uuid().v4(),
      title: 'Upcoming Subscriptions',
      message: 'You have ${upcomingSubs.length} subscription(s) renewing in the next 7 days.',
      amount: totalSubCost,
      severity: InsightSeverity.warning,
      actionLabel: 'Manage Subs',
      actionRoute: '/subscriptions',
      createdAt: now,
      icon: Icons.autorenew,
    ));
  }

  // 3. Overdue Bills
  final overdueBills = bills.where((b) => b.status != 'paid' && b.dueDate.isBefore(now)).toList();
  if (overdueBills.isNotEmpty) {
    final totalOverdue = overdueBills.fold<double>(0.0, (sum, b) => sum + b.amount);
    insights.add(InsightCardData(
      id: const Uuid().v4(),
      title: 'Overdue Bills',
      message: 'You have ${overdueBills.length} unpaid bill(s) past their due date.',
      amount: totalOverdue,
      severity: InsightSeverity.danger,
      actionLabel: 'Pay Bills',
      actionRoute: '/bills',
      createdAt: now,
      icon: Icons.receipt_long,
    ));
  }

  // 4. Cash Flow Warning
  if (currentSummary.income > 0 && currentSummary.expense > currentSummary.income) {
    insights.add(InsightCardData(
      id: const Uuid().v4(),
      title: 'Cash Flow Warning',
      message: 'Your current month expenses have exceeded your income.',
      severity: InsightSeverity.danger,
      actionLabel: 'View Cashflow',
      actionRoute: '/reports',
      createdAt: now,
      icon: Icons.trending_down,
    ));
  }

  // 5. Uncategorized Transactions
  final uncategorized = txns.where((t) => t.categoryId == null).length;
  if (uncategorized > 3) {
    insights.add(InsightCardData(
      id: const Uuid().v4(),
      title: 'Uncategorized Transactions',
      message: 'You have $uncategorized transactions without a category. Categorizing them improves analytics.',
      severity: InsightSeverity.warning,
      actionLabel: 'Categorize Now',
      actionRoute: '/transactions',
      createdAt: now,
      icon: Icons.category,
    ));
  }

  // 6. Trading Loss Warning
  double tradingProfit = 0;
  double tradingLoss = 0;
  double tradingCharges = 0;
  for (final t in txns) {
    if (t.date.year == now.year && t.date.month == now.month) {
      if (t.moneyAction == 'trading_profit') tradingProfit += t.amount;
      if (t.moneyAction == 'trading_loss') tradingLoss += t.amount;
      if (t.moneyAction == 'trading_charges') tradingCharges += t.amount;
    }
  }
  final totalTradingDeductions = tradingLoss + tradingCharges;
  if (totalTradingDeductions > 0 && totalTradingDeductions > tradingProfit) {
    insights.add(InsightCardData(
      id: const Uuid().v4(),
      title: 'Trading Loss Warning',
      message: 'Your trading losses and charges exceed your profits this month.',
      severity: InsightSeverity.danger,
      actionLabel: 'Review Trading',
      actionRoute: '/trading',
      createdAt: now,
      icon: Icons.show_chart,
    ));
  }

  // 7. Travel Budget Burn Rate
  for (final travel in travels) {
    if (travel.budgetAmount > 0) {
      final travelTxns = txns.where((t) => t.linkedTravelId == travel.id).toList();
      final spent = travelTxns.fold<double>(0.0, (sum, t) {
        if (t.moneyAction == 'travel_expense' || t.moneyAction == 'travel_booking' || t.moneyAction == 'travel_split_paid') {
          return sum + t.amount;
        } else if (t.moneyAction == 'travel_refund' || t.moneyAction == 'travel_split_received') {
          return sum - t.amount;
        }
        return sum;
      });
      
      final pct = (spent / travel.budgetAmount) * 100;
      if (pct > 100) {
        insights.add(InsightCardData(
          id: const Uuid().v4(),
          title: 'Travel Overbudget',
          message: 'You have exceeded the budget for "${travel.title}".',
          amount: spent,
          percentage: pct,
          severity: InsightSeverity.danger,
          actionLabel: 'Review Trip',
          actionRoute: '/travel/${travel.id}',
          createdAt: now,
          icon: Icons.flight,
        ));
      } else if (pct > 80) {
        insights.add(InsightCardData(
          id: const Uuid().v4(),
          title: 'Travel Budget Warning',
          message: 'You have spent ${pct.toStringAsFixed(1)}% of your budget for "${travel.title}".',
          amount: spent,
          percentage: pct,
          severity: InsightSeverity.warning,
          actionLabel: 'Review Trip',
          actionRoute: '/travel/${travel.id}',
          createdAt: now,
          icon: Icons.flight,
        ));
      }
    }
  }

  // 8. Pending Receivables Reminder
  final unpaidReceivables = pending.where((p) => p.type == 'receivable' && p.status != 'paid' && p.status != 'settled').toList();
  if (unpaidReceivables.isNotEmpty) {
    final overdue = unpaidReceivables.where((p) => p.dueDate.isBefore(now)).toList();
    final totalUnpaid = unpaidReceivables.fold<double>(0.0, (sum, p) => sum + p.amount);
    
    insights.add(InsightCardData(
      id: const Uuid().v4(),
      title: overdue.isNotEmpty ? 'Overdue Receivables' : 'Pending Receivables',
      message: overdue.isNotEmpty ? 'You have ${overdue.length} overdue receivable(s) to collect.' : 'You have unpaid receivables waiting to be collected.',
      amount: totalUnpaid,
      severity: overdue.isNotEmpty ? InsightSeverity.danger : InsightSeverity.warning,
      actionLabel: 'Collect Money',
      actionRoute: '/pending-payments',
      createdAt: now,
      icon: Icons.handshake,
    ));
  }

  // 9. Business Profit Drop
  double currentBizIncome = 0;
  double currentBizExpense = 0;
  double prevBizIncome = 0;
  double prevBizExpense = 0;
  
  for (final t in txns) {
    final action = t.moneyAction;
    if (action == 'client_payment' || action == 'business_expense' || action == 'project_expense') {
      if (t.date.year == now.year && t.date.month == now.month) {
        if (action == 'client_payment') {
          currentBizIncome += t.amount;
        } else {
          currentBizExpense += t.amount;
        }
      } else if (t.date.year == now.year && t.date.month == now.month - 1) { // roughly previous month
        if (action == 'client_payment') {
          prevBizIncome += t.amount;
        } else {
          prevBizExpense += t.amount;
        }
      }
    }
  }
  
  final currentBizProfit = currentBizIncome - currentBizExpense;
  final prevBizProfit = prevBizIncome - prevBizExpense;
  
  if (prevBizProfit > 0 && currentBizProfit < prevBizProfit && currentBizProfit < (prevBizProfit * 0.8)) {
    insights.add(InsightCardData(
      id: const Uuid().v4(),
      title: 'Business Profit Drop',
      message: 'Your business profit is tracking lower than last month.',
      amount: currentBizProfit,
      severity: InsightSeverity.warning,
      actionLabel: 'View Business',
      actionRoute: '/business',
      createdAt: now,
      icon: Icons.store,
    ));
  }

  // 10. Goal Progress Slowdown
  for (final goal in goals) {
    if (goal.targetAmount > 0 && goal.currentAmount < goal.targetAmount) {
      final totalDays = goal.targetDate.difference(goal.createdAt).inDays;
      final daysPassed = now.difference(goal.createdAt).inDays;
      
      if (totalDays > 0 && daysPassed > 0) {
        final expectedProgress = (daysPassed / totalDays) * goal.targetAmount;
        if (goal.currentAmount < (expectedProgress * 0.8)) { // 20% behind schedule
          insights.add(InsightCardData(
            id: const Uuid().v4(),
            title: 'Goal Falling Behind',
            message: 'You are behind schedule for reaching "${goal.name}".',
            severity: InsightSeverity.warning,
            actionLabel: 'View Goals',
            actionRoute: '/goals', // Assuming goals route exists, if not we can omit actionRoute or handle it gracefully
            createdAt: now,
            icon: Icons.track_changes,
          ));
        }
      }
    }
  }

  // 11. Daily Safe Spend Risk
  double todayExpense = 0;
  for (final t in txns) {
    if (t.date.year == now.year && t.date.month == now.month && t.date.day == now.day) {
      final action = MoneyAction.values.firstWhere((e) => e.name == t.moneyAction, orElse: () => MoneyAction.normal_expense);
      if (action.countsAsMonthlyExpense) todayExpense += t.amount;
    }
  }
  
  if (safeSpend > 0 && todayExpense > safeSpend) {
    insights.add(InsightCardData(
      id: const Uuid().v4(),
      title: 'Safe Spend Exceeded',
      message: 'You have exceeded your daily safe spend limit of ${CurrencyFormatter.format(safeSpend)}.',
      amount: todayExpense,
      severity: InsightSeverity.warning,
      actionLabel: 'View Reports',
      actionRoute: '/reports',
      createdAt: now,
      icon: Icons.warning_amber,
    ));
  }

  // 12. Income Drop Warning
  double currentIncome = currentSummary.income;
  double prevIncome = 0;
  for (final t in txns) {
    if (t.date.year == now.year && t.date.month == now.month - 1) { // roughly previous month
      final action = MoneyAction.values.firstWhere((e) => e.name == t.moneyAction, orElse: () => MoneyAction.normal_expense);
      if (action.countsAsMonthlyIncome) prevIncome += t.amount;
    }
  }
  
  if (prevIncome > 0 && currentIncome < (prevIncome * 0.8) && now.day > 20) { // Check late in the month
    insights.add(InsightCardData(
      id: const Uuid().v4(),
      title: 'Income Drop Warning',
      message: 'Your income this month is significantly lower than last month.',
      amount: currentIncome,
      severity: InsightSeverity.warning,
      actionLabel: 'View Income Calendar',
      actionRoute: '/income-calendar', // Assuming this route exists
      createdAt: now,
      icon: Icons.trending_down,
    ));
  }

  // --- HEALTHY INSIGHTS (Shown only if there are few warnings, or at the end) ---
  
  // Sort insights by severity: Danger > Warning > Neutral > Good
  insights.sort((a, b) => b.severity.index.compareTo(a.severity.index));
  
  // If no warnings or dangers, populate positive insights
  final hasProblems = insights.any((i) => i.severity == InsightSeverity.danger || i.severity == InsightSeverity.warning);
  
  if (!hasProblems) {
    if (currentSummary.savings > 0) {
      insights.add(InsightCardData(
        id: const Uuid().v4(),
        title: 'Great Savings',
        message: 'You saved ${CurrencyFormatter.format(currentSummary.savings)} this month. Keep it up!',
        severity: InsightSeverity.good,
        createdAt: now,
        icon: Icons.savings,
      ));
    }
    
    if (overdueBills.isEmpty) {
      insights.add(InsightCardData(
        id: const Uuid().v4(),
        title: 'Bills on Track',
        message: 'You have no overdue bills. Everything is paid on time.',
        severity: InsightSeverity.good,
        createdAt: now,
        icon: Icons.check_circle,
      ));
    }
    
    if (wasteSpending == 0) {
      insights.add(InsightCardData(
        id: const Uuid().v4(),
        title: 'Zero Waste',
        message: 'You have no waste spending tracked this month.',
        severity: InsightSeverity.good,
        createdAt: now,
        icon: Icons.eco,
      ));
    }
    
    if (todayExpense <= safeSpend && safeSpend > 0) {
      insights.add(InsightCardData(
        id: const Uuid().v4(),
        title: 'Safe Spending',
        message: 'You are well within your daily safe spending limit.',
        severity: InsightSeverity.good,
        createdAt: now,
        icon: Icons.verified,
      ));
    }
  }

  return insights;
});
