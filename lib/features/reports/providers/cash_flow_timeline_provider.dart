import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../transactions/providers/transactions_provider.dart';
import '../../transactions/providers/transactions_display_provider.dart';
import '../../transactions/models/transaction_display_data.dart';
import '../../../data/models/transaction_model.dart';

class CashFlowGroup {
  final String title;
  final List<TransactionDisplayData> transactions;
  final double incomeTotal;
  final double expenseTotal;

  CashFlowGroup({
    required this.title,
    required this.transactions,
    required this.incomeTotal,
    required this.expenseTotal,
  });
}

class CashFlowItem {
  final TransactionModel model;
  final TransactionDisplayData display;
  CashFlowItem(this.model, this.display);
}

final cashFlowTimelineProvider = FutureProvider.autoDispose<List<CashFlowGroup>>((ref) async {
  final txns = await ref.watch(transactionsProvider.future);
  if (txns.isEmpty) return [];

  final displayDataList = await ref.watch(transactionsDisplayProvider(txns).future);

  // Zip them
  final items = <CashFlowItem>[];
  for (var i = 0; i < txns.length; i++) {
    items.add(CashFlowItem(txns[i], displayDataList[i]));
  }

  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  final yesterday = today.subtract(const Duration(days: 1));
  final thisWeekStart = today.subtract(Duration(days: today.weekday - 1));
  final lastWeekStart = thisWeekStart.subtract(const Duration(days: 7));
  final thisMonthStart = DateTime(now.year, now.month, 1);
  
  final groups = <String, List<CashFlowItem>>{
    'Today': [],
    'Yesterday': [],
    'This Week': [],
    'Last Week': [],
    'This Month': [],
    'Older': [],
  };

  for (var item in items) {
    final t = item.model;
    final date = DateTime(t.date.year, t.date.month, t.date.day);
    
    if (date.isAtSameMomentAs(today)) {
      groups['Today']!.add(item);
    } else if (date.isAtSameMomentAs(yesterday)) {
      groups['Yesterday']!.add(item);
    } else if (date.isAfter(thisWeekStart.subtract(const Duration(days: 1))) && date.isBefore(today)) {
      groups['This Week']!.add(item);
    } else if (date.isAfter(lastWeekStart.subtract(const Duration(days: 1))) && date.isBefore(thisWeekStart)) {
      groups['Last Week']!.add(item);
    } else if (date.isAfter(thisMonthStart.subtract(const Duration(days: 1))) && date.isBefore(lastWeekStart)) {
      groups['This Month']!.add(item);
    } else {
      groups['Older']!.add(item);
    }
  }

  final result = <CashFlowGroup>[];
  for (final entry in groups.entries) {
    if (entry.value.isEmpty) continue;
    
    double income = 0;
    double expense = 0;
    for (var item in entry.value) {
      if (item.model.type == 'income') {
        income += item.model.amount;
      } else if (item.model.type == 'expense') {
        expense += item.model.amount;
      }
    }
    
    entry.value.sort((a, b) => b.model.date.compareTo(a.model.date));
    
    result.add(CashFlowGroup(
      title: entry.key,
      transactions: entry.value.map((e) => e.display).toList(),
      incomeTotal: income,
      expenseTotal: expense,
    ));
  }
  
  return result;
});
