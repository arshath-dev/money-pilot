import 'dart:convert';
import 'dart:io';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';

import '../../transactions/providers/transactions_provider.dart';
import '../../pending/providers/pending_payments_provider.dart';

// --- Tax Reserve Settings ---
class BusinessSettingsNotifier extends StateNotifier<double> {
  BusinessSettingsNotifier() : super(20.0) {
    _load();
  }

  Future<void> _load() async {
    try {
      final dir = await getApplicationDocumentsDirectory();
      final file = File('${dir.path}/business_settings.json');
      if (await file.exists()) {
        final content = await file.readAsString();
        final data = jsonDecode(content);
        if (data['taxReservePercent'] != null) {
          state = (data['taxReservePercent'] as num).toDouble();
        }
      }
    } catch (e) {
      // Ignore and use default
    }
  }

  Future<void> setTaxReservePercent(double percent) async {
    state = percent.clamp(0.0, 50.0);
    try {
      final dir = await getApplicationDocumentsDirectory();
      final file = File('${dir.path}/business_settings.json');
      await file.writeAsString(jsonEncode({'taxReservePercent': state}));
    } catch (e) {
      // Ignore
    }
  }
}

final businessSettingsProvider = StateNotifierProvider<BusinessSettingsNotifier, double>((ref) {
  return BusinessSettingsNotifier();
});

// --- Analytics Models ---
class ReceivableAging {
  final double totalOutstanding;
  final double overdueAmount;
  final double dueThisWeekAmount;
  final Map<String, double> clientPending;
  final Map<String, double> projectPending;

  ReceivableAging({
    required this.totalOutstanding,
    required this.overdueAmount,
    required this.dueThisWeekAmount,
    required this.clientPending,
    required this.projectPending,
  });
}

class BusinessAnalyticsData {
  final double monthlyIncome;
  final double monthlyExpense;
  final double monthlyProfit;
  final double yearlyIncome;
  final double yearlyExpense;
  final double yearlyProfit;
  final double taxReservePercent;
  final double monthlyTaxReserve;
  final double yearlyTaxReserve;
  final double monthlyProfitAfterTax;
  final double yearlyProfitAfterTax;
  final ReceivableAging receivableAging;

  BusinessAnalyticsData({
    required this.monthlyIncome,
    required this.monthlyExpense,
    required this.monthlyProfit,
    required this.yearlyIncome,
    required this.yearlyExpense,
    required this.yearlyProfit,
    required this.taxReservePercent,
    required this.monthlyTaxReserve,
    required this.yearlyTaxReserve,
    required this.monthlyProfitAfterTax,
    required this.yearlyProfitAfterTax,
    required this.receivableAging,
  });
}

// --- Main Provider ---
final businessAnalyticsProvider = FutureProvider<BusinessAnalyticsData>((ref) async {
  final txns = await ref.watch(transactionsProvider.future);
  final pending = await ref.watch(pendingPaymentsProvider.future);
  final taxReservePercent = ref.watch(businessSettingsProvider);

  final now = DateTime.now();

  double monthlyIncome = 0;
  double monthlyExpense = 0;
  double yearlyIncome = 0;
  double yearlyExpense = 0;

  bool isBusinessTxn(t) {
    return t.lifeArea?.toLowerCase() == 'business' ||
        t.linkedClientId != null ||
        t.linkedProjectId != null ||
        t.moneyAction == 'client_payment' ||
        t.moneyAction == 'business_expense' ||
        t.moneyAction == 'project_expense';
  }

  for (final t in txns) {
    if (isBusinessTxn(t)) {
      bool isIncome = t.type == 'income' || t.moneyAction == 'client_payment';
      bool isExpense = t.type == 'expense' || t.moneyAction == 'business_expense' || t.moneyAction == 'project_expense';
      
      // Yearly
      if (t.date.year == now.year) {
        if (isIncome) yearlyIncome += t.amount;
        if (isExpense) yearlyExpense += t.amount;
      }
      
      // Monthly
      if (t.date.year == now.year && t.date.month == now.month) {
        if (isIncome) monthlyIncome += t.amount;
        if (isExpense) monthlyExpense += t.amount;
      }
    }
  }

  final monthlyProfit = monthlyIncome - monthlyExpense;
  final yearlyProfit = yearlyIncome - yearlyExpense;

  final monthlyTaxReserve = monthlyProfit > 0 ? (monthlyProfit * (taxReservePercent / 100)) : 0.0;
  final yearlyTaxReserve = yearlyProfit > 0 ? (yearlyProfit * (taxReservePercent / 100)) : 0.0;

  final monthlyProfitAfterTax = monthlyProfit - monthlyTaxReserve;
  final yearlyProfitAfterTax = yearlyProfit - yearlyTaxReserve;

  // Receivables Logic
  double totalOutstanding = 0;
  double overdueAmount = 0;
  double dueThisWeekAmount = 0;
  Map<String, double> clientPending = {};
  Map<String, double> projectPending = {};

  final endOfWeek = now.add(const Duration(days: 7));

  for (final p in pending) {
    if (p.type == 'receivable' && p.status != 'paid' && p.status != 'settled') {
      if (p.linkedClientId != null || p.linkedProjectId != null) {
        totalOutstanding += p.amount;

        if (p.dueDate.isBefore(now)) {
          overdueAmount += p.amount;
        } else if (p.dueDate.isBefore(endOfWeek)) {
          dueThisWeekAmount += p.amount;
        }

        if (p.linkedClientId != null) {
          clientPending[p.linkedClientId!] = (clientPending[p.linkedClientId!] ?? 0) + p.amount;
        }
        if (p.linkedProjectId != null) {
          projectPending[p.linkedProjectId!] = (projectPending[p.linkedProjectId!] ?? 0) + p.amount;
        }
      }
    }
  }

  return BusinessAnalyticsData(
    monthlyIncome: monthlyIncome,
    monthlyExpense: monthlyExpense,
    monthlyProfit: monthlyProfit,
    yearlyIncome: yearlyIncome,
    yearlyExpense: yearlyExpense,
    yearlyProfit: yearlyProfit,
    taxReservePercent: taxReservePercent,
    monthlyTaxReserve: monthlyTaxReserve,
    yearlyTaxReserve: yearlyTaxReserve,
    monthlyProfitAfterTax: monthlyProfitAfterTax,
    yearlyProfitAfterTax: yearlyProfitAfterTax,
    receivableAging: ReceivableAging(
      totalOutstanding: totalOutstanding,
      overdueAmount: overdueAmount,
      dueThisWeekAmount: dueThisWeekAmount,
      clientPending: clientPending,
      projectPending: projectPending,
    ),
  );
});
