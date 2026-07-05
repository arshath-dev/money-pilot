import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../data/models/account_model.dart';
import '../../../data/models/transaction_model.dart';
import '../../../data/repositories/providers.dart';
import '../../dashboard/providers/dashboard_provider.dart';

enum TradingTimeRange {
  today,
  thisWeek,
  thisMonth,
  lastMonth,
  custom,
  allTime
}

enum TradingActionFilter {
  all,
  deposit,
  withdrawal,
  profit,
  loss,
  charges
}

final tradingTimeRangeProvider = StateProvider<TradingTimeRange>((ref) => TradingTimeRange.allTime);
final tradingCustomRangeProvider = StateProvider<DateTimeRange?>((ref) => null);
final tradingActionFilterProvider = StateProvider<TradingActionFilter>((ref) => TradingActionFilter.all);
final tradingAccountFilterProvider = StateProvider<String?>((ref) => null); // null means all accounts

class TradingMetricsModel {
  final double totalDeposited;
  final double totalWithdrawn;
  final double totalProfit;
  final double totalLoss;
  final double totalCharges;
  final double netPnl;
  final double allTimeReturnPercentage;
  final double periodReturnPercentage;
  final bool usedFallbackPeriodReturn;
  
  TradingMetricsModel({
    required this.totalDeposited,
    required this.totalWithdrawn,
    required this.totalProfit,
    required this.totalLoss,
    required this.totalCharges,
    required this.netPnl,
    required this.allTimeReturnPercentage,
    required this.periodReturnPercentage,
    this.usedFallbackPeriodReturn = false,
  });
}

// Provides all trading accounts
class TradingAccountsNotifier extends AsyncNotifier<List<AccountModel>> {
  @override
  Future<List<AccountModel>> build() async {
    final accounts = await ref.watch(accountsProvider.future);
    return accounts.where((a) => a.type == 'trading').toList();
  }
}
final tradingAccountsProvider = AsyncNotifierProvider<TradingAccountsNotifier, List<AccountModel>>(TradingAccountsNotifier.new);

DateTimeRange? _getDateRange(TradingTimeRange range, DateTimeRange? customRange) {
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  switch (range) {
    case TradingTimeRange.today:
      return DateTimeRange(start: today, end: today.add(const Duration(days: 1)).subtract(const Duration(milliseconds: 1)));
    case TradingTimeRange.thisWeek:
      int daysSinceMonday = now.weekday - 1;
      final startOfWeek = today.subtract(Duration(days: daysSinceMonday));
      final endOfWeek = startOfWeek.add(const Duration(days: 7)).subtract(const Duration(milliseconds: 1));
      return DateTimeRange(start: startOfWeek, end: endOfWeek);
    case TradingTimeRange.thisMonth:
      return DateTimeRange(
        start: DateTime(now.year, now.month, 1),
        end: DateTime(now.year, now.month + 1, 1).subtract(const Duration(milliseconds: 1)),
      );
    case TradingTimeRange.lastMonth:
      return DateTimeRange(
        start: DateTime(now.year, now.month - 1, 1),
        end: DateTime(now.year, now.month, 1).subtract(const Duration(milliseconds: 1)),
      );
    case TradingTimeRange.custom:
      return customRange;
    case TradingTimeRange.allTime:
      return null;
  }
}

// Provides Trading Metrics
class TradingMetricsNotifier extends AsyncNotifier<TradingMetricsModel> {
  @override
  Future<TradingMetricsModel> build() async {
    final repo = ref.watch(transactionRepositoryProvider);
    final allTransactions = await repo.getTransactions();
    
    final timeRange = ref.watch(tradingTimeRangeProvider);
    final customRange = ref.watch(tradingCustomRangeProvider);
    final accountIdFilter = ref.watch(tradingAccountFilterProvider);
    
    final dateRange = _getDateRange(timeRange, customRange);

    // 1. Calculate All-Time metrics for All-Time Return %
    double allTimeDeposited = 0.0;
    double allTimeProfit = 0.0;
    double allTimeLoss = 0.0;
    double allTimeCharges = 0.0;
    
    for (var t in allTransactions) {
      if (accountIdFilter != null && t.accountId != accountIdFilter && t.toAccountId != accountIdFilter) continue;
      
      final action = t.moneyAction.toLowerCase().replaceAll('_', '');
      
      if (action == 'tradingdeposit') {
        allTimeDeposited += t.amount;
      } else if (action == 'tradingprofit') {
        allTimeProfit += t.amount;
      } else if (action == 'tradingloss') {
        allTimeLoss += t.amount;
      } else if (action == 'tradingcharges') {
        allTimeCharges += t.amount;
      }
    }
    
    final allTimeNetPnl = allTimeProfit - allTimeLoss - allTimeCharges;
    final allTimeReturnPercentage = allTimeDeposited > 0 ? (allTimeNetPnl / allTimeDeposited) * 100 : 0.0;

    // 2. Filter transactions for the selected period
    List<TransactionModel> periodTransactions = allTransactions;
    if (dateRange != null) {
      periodTransactions = allTransactions.where((t) => 
        t.date.isAfter(dateRange.start.subtract(const Duration(milliseconds: 1))) && 
        t.date.isBefore(dateRange.end.add(const Duration(milliseconds: 1)))
      ).toList();
    }
    
    double periodDeposited = 0.0;
    double periodWithdrawn = 0.0;
    double periodProfit = 0.0;
    double periodLoss = 0.0;
    double periodCharges = 0.0;
    
    for (var t in periodTransactions) {
      if (accountIdFilter != null && t.accountId != accountIdFilter && t.toAccountId != accountIdFilter) continue;
      
      final action = t.moneyAction.toLowerCase().replaceAll('_', '');
      
      if (action == 'tradingdeposit') {
        periodDeposited += t.amount;
      } else if (action == 'tradingwithdrawal') {
        periodWithdrawn += t.amount;
      } else if (action == 'tradingprofit') {
        periodProfit += t.amount;
      } else if (action == 'tradingloss') {
        periodLoss += t.amount;
      } else if (action == 'tradingcharges') {
        periodCharges += t.amount;
      }
    }
    
    final periodNetPnl = periodProfit - periodLoss - periodCharges;
    
    // 3. Calculate Period Return %
    double periodReturnPercentage = 0.0;
    bool usedFallback = false;

    if (timeRange == TradingTimeRange.allTime) {
      periodReturnPercentage = allTimeReturnPercentage;
    } else if (dateRange != null) {
      double capitalAtStart = 0.0;
      for (var t in allTransactions) {
        if (accountIdFilter != null && t.accountId != accountIdFilter && t.toAccountId != accountIdFilter) continue;
        if (t.date.isBefore(dateRange.start)) {
          final action = t.moneyAction.toLowerCase().replaceAll('_', '');
          if (action == 'tradingdeposit') {
            capitalAtStart += t.amount;
          } else if (action == 'tradingwithdrawal') {
            capitalAtStart -= t.amount;
          } else if (action == 'tradingprofit') {
            capitalAtStart += t.amount;
          } else if (action == 'tradingloss' || action == 'tradingcharges') {
            capitalAtStart -= t.amount;
          }
        }
      }
      
      if (capitalAtStart > 0) {
        periodReturnPercentage = (periodNetPnl / capitalAtStart) * 100;
      } else if (periodDeposited > 0) {
        // Fallback: use period deposited
        periodReturnPercentage = (periodNetPnl / periodDeposited) * 100;
        usedFallback = true;
      }
    }
    
    return TradingMetricsModel(
      totalDeposited: periodDeposited,
      totalWithdrawn: periodWithdrawn,
      totalProfit: periodProfit,
      totalLoss: periodLoss,
      totalCharges: periodCharges,
      netPnl: periodNetPnl,
      allTimeReturnPercentage: allTimeReturnPercentage,
      periodReturnPercentage: periodReturnPercentage,
      usedFallbackPeriodReturn: usedFallback,
    );
  }
}
final tradingMetricsProvider = AsyncNotifierProvider<TradingMetricsNotifier, TradingMetricsModel>(TradingMetricsNotifier.new);

// Provides filtered Trading Transactions for the list
class FilteredTradingTransactionsNotifier extends AsyncNotifier<List<TransactionModel>> {
  @override
  Future<List<TransactionModel>> build() async {
    final repo = ref.watch(transactionRepositoryProvider);
    final allTransactions = await repo.getTransactions();
    
    final timeRange = ref.watch(tradingTimeRangeProvider);
    final customRange = ref.watch(tradingCustomRangeProvider);
    final actionFilter = ref.watch(tradingActionFilterProvider);
    final accountIdFilter = ref.watch(tradingAccountFilterProvider);
    
    final dateRange = _getDateRange(timeRange, customRange);
    
    return allTransactions.where((t) {
      // Must be a trading transaction
      final action = t.moneyAction.toLowerCase().replaceAll('_', '');
      final isTrading = action.startsWith('trading');
      if (!isTrading) return false;
      
      // Account filter
      if (accountIdFilter != null && t.accountId != accountIdFilter && t.toAccountId != accountIdFilter) return false;
      
      // Date filter
      if (dateRange != null) {
        if (t.date.isBefore(dateRange.start.subtract(const Duration(milliseconds: 1))) || 
            t.date.isAfter(dateRange.end.add(const Duration(milliseconds: 1)))) {
          return false;
        }
      }
      
      // Action filter
      if (actionFilter != TradingActionFilter.all) {
        if (actionFilter == TradingActionFilter.deposit && action != 'tradingdeposit') return false;
        if (actionFilter == TradingActionFilter.withdrawal && action != 'tradingwithdrawal') return false;
        if (actionFilter == TradingActionFilter.profit && action != 'tradingprofit') return false;
        if (actionFilter == TradingActionFilter.loss && action != 'tradingloss') return false;
        if (actionFilter == TradingActionFilter.charges && action != 'tradingcharges') return false;
      }
      
      return true;
    }).toList()..sort((a, b) => b.date.compareTo(a.date));
  }
}
final filteredTradingTransactionsProvider = AsyncNotifierProvider<FilteredTradingTransactionsNotifier, List<TransactionModel>>(FilteredTradingTransactionsNotifier.new);
