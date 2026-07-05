import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../data/models/account_model.dart';
import '../../../data/models/transaction_model.dart';
import '../../../data/repositories/providers.dart';
import '../../../core/constants/money_action.dart';

final accountsProvider = FutureProvider<List<AccountModel>>((ref) async {
  final repo = ref.watch(accountRepositoryProvider);
  return await repo.getAccounts();
});

final totalBalanceProvider = FutureProvider<double>((ref) async {
  final accounts = await ref.watch(accountsProvider.future);
  return accounts.fold<double>(0.0, (sum, acc) => sum + acc.currentBalance);
});

final availableBalanceProvider = FutureProvider<double>((ref) async {
  final accounts = await ref.watch(accountsProvider.future);
  final validTypes = ['cash', 'bank', 'upi', 'wallet'];
  final available = accounts.where((a) => validTypes.contains(a.type.toLowerCase()));
  return available.fold<double>(0.0, (sum, acc) => sum + acc.currentBalance);
});

final tradingCapitalProvider = FutureProvider<double>((ref) async {
  final accounts = await ref.watch(accountsProvider.future);
  final trading = accounts.where((a) => a.type.toLowerCase() == 'trading');
  return trading.fold<double>(0.0, (sum, acc) => sum + acc.currentBalance);
});

final recentTransactionsProvider = FutureProvider<List<TransactionModel>>((ref) async {
  final repo = ref.watch(transactionRepositoryProvider);
  final transactions = await repo.getTransactions();
  return transactions.take(5).toList(); // Last 5 transactions
});

class MonthlySummary {
  final double income;
  final double expense;
  
  MonthlySummary({required this.income, required this.expense});
  
  double get savings => income - expense;
  double get savingsRate => income > 0 ? (savings / income) * 100 : 0;
}

final currentMonthSummaryProvider = FutureProvider<MonthlySummary>((ref) async {
  final repo = ref.watch(transactionRepositoryProvider);
  final now = DateTime.now();
  final startOfMonth = DateTime(now.year, now.month, 1);
  final endOfMonth = DateTime(now.year, now.month + 1, 0, 23, 59, 59);
  
  final transactions = await repo.getTransactions(startDate: startOfMonth, endDate: endOfMonth);
  
  double income = 0;
  double expense = 0;
  
  for (final t in transactions) {
    // Safely parse moneyAction string to Enum
    final action = MoneyAction.values.firstWhere(
      (e) => e.name == t.moneyAction, 
      orElse: () => MoneyAction.normal_expense
    );
    
    if (action.countsAsMonthlyIncome) income += t.amount;
    if (action.countsAsMonthlyExpense) expense += t.amount;
  }
  
  return MonthlySummary(income: income, expense: expense);
});

final dailySafeSpendProvider = FutureProvider<double>((ref) async {
  final availableBalance = await ref.watch(availableBalanceProvider.future);
  // Note: Will subtract 'Total Bills left this month' in future updates
  
  final now = DateTime.now();
  final endOfMonth = DateTime(now.year, now.month + 1, 0);
  final daysLeft = endOfMonth.day - now.day + 1; // +1 includes today
  
  if (daysLeft <= 0) return availableBalance;
  return availableBalance / daysLeft;
});

final todaysSpendingProvider = FutureProvider<double>((ref) async {
  final repo = ref.watch(transactionRepositoryProvider);
  final now = DateTime.now();
  final startOfDay = DateTime(now.year, now.month, now.day);
  final endOfDay = DateTime(now.year, now.month, now.day, 23, 59, 59);
  
  final transactions = await repo.getTransactions(startDate: startOfDay, endDate: endOfDay);
  
  double todayExpense = 0;
  for (final t in transactions) {
    final action = MoneyAction.values.firstWhere(
      (e) => e.name == t.moneyAction, 
      orElse: () => MoneyAction.normal_expense
    );
    if (action.countsAsMonthlyExpense) {
      todayExpense += t.amount;
    }
  }
  return todayExpense;
});
