import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../transactions/providers/transactions_provider.dart';
import '../../pending/providers/pending_payments_provider.dart';

enum IncomeCalendarFilter {
  all,
  received,
  expected,
  business,
  trading,
  investment,
  travel,
  cashAdjustment,
}

final incomeCalendarFilterProvider = StateProvider<IncomeCalendarFilter>((ref) => IncomeCalendarFilter.all);
final selectedIncomeCalendarDateProvider = StateProvider<DateTime>((ref) => DateTime.now());

class IncomeCalendarEntry {
  final String id;
  final String title;
  final double amount;
  final DateTime date;
  final String type; // 'received', 'expected', 'overdue'
  final String source; // 'transaction', 'pendingPayment'
  final String? moneyAction;
  final String? accountId;
  final String? clientId;
  final String? projectId;
  final String? pendingPaymentId;
  final String? transactionId;
  final String? receivedFromName;

  IncomeCalendarEntry({
    required this.id,
    required this.title,
    required this.amount,
    required this.date,
    required this.type,
    required this.source,
    this.moneyAction,
    this.accountId,
    this.clientId,
    this.projectId,
    this.pendingPaymentId,
    this.transactionId,
    this.receivedFromName,
  });
}

final incomeCalendarProvider = FutureProvider<Map<DateTime, List<IncomeCalendarEntry>>>((ref) async {
  final transactions = await ref.watch(transactionsProvider.future);
  final pendingPayments = await ref.watch(pendingPaymentsProvider.future);
  final filter = ref.watch(incomeCalendarFilterProvider);

  final List<IncomeCalendarEntry> allEntries = [];
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);

  // Process Transactions
  final validIncomeActions = [
    'normal_income',
    'client_payment',
    'trading_profit',
    'investment_return',
    'travel_refund',
    'travel_split_received',
    'cash_adjustment_income'
  ];

  for (final t in transactions) {
    if (validIncomeActions.contains(t.moneyAction)) {
      allEntries.add(IncomeCalendarEntry(
        id: t.id,
        title: t.title ?? 'Income',
        amount: t.amount,
        date: DateTime(t.date.year, t.date.month, t.date.day),
        type: 'received',
        source: 'transaction',
        moneyAction: t.moneyAction,
        accountId: t.accountId,
        clientId: t.linkedClientId,
        projectId: t.linkedProjectId,
        transactionId: t.id,
        receivedFromName: t.receivedFromName,
      ));
    }
  }

  // Process Pending Receivables
  for (final p in pendingPayments) {
    if (p.type == 'receivable' && p.status != 'paid') {
      final dueDate = DateTime(p.dueDate.year, p.dueDate.month, p.dueDate.day);
      final isOverdue = dueDate.isBefore(today);
      
      allEntries.add(IncomeCalendarEntry(
        id: p.id,
        title: p.note ?? 'Expected Receivable',
        amount: p.amount,
        date: dueDate,
        type: isOverdue ? 'overdue' : 'expected',
        source: 'pendingPayment',
        clientId: p.linkedClientId,
        projectId: p.linkedProjectId,
        pendingPaymentId: p.id,
      ));
    }
  }

  // Apply Filter
  final filteredEntries = allEntries.where((e) {
    switch (filter) {
      case IncomeCalendarFilter.all:
        return true;
      case IncomeCalendarFilter.received:
        return e.source == 'transaction';
      case IncomeCalendarFilter.expected:
        return e.source == 'pendingPayment';
      case IncomeCalendarFilter.business:
        return e.moneyAction == 'client_payment' || e.clientId != null || e.projectId != null;
      case IncomeCalendarFilter.trading:
        return e.moneyAction == 'trading_profit';
      case IncomeCalendarFilter.investment:
        return e.moneyAction == 'investment_return';
      case IncomeCalendarFilter.travel:
        return e.moneyAction == 'travel_refund' || e.moneyAction == 'travel_split_received';
      case IncomeCalendarFilter.cashAdjustment:
        return e.moneyAction == 'cash_adjustment_income';
    }
  }).toList();

  // Group by Date
  final Map<DateTime, List<IncomeCalendarEntry>> grouped = {};
  for (final entry in filteredEntries) {
    if (!grouped.containsKey(entry.date)) {
      grouped[entry.date] = [];
    }
    grouped[entry.date]!.add(entry);
  }

  return grouped;
});
