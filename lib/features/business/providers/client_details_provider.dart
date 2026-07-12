import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../data/models/client_model.dart';
import '../../../data/models/project_model.dart';
import '../../../data/models/transaction_model.dart';
import '../../../data/models/pending_payment_model.dart';
import '../../../data/repositories/providers.dart';
import '../../transactions/providers/transactions_provider.dart';
import '../../pending/providers/pending_payments_provider.dart';

class ClientDetails {
  final ClientModel client;
  final List<ProjectModel> projects;
  final List<TransactionModel> transactions;
  final List<PendingPaymentModel> pendingPayments;
  final double totalReceived;
  final double totalExpenses;
  final double profit;
  final double totalPending;
  final double overdueAmount;
  final double ltv;
  final double averageProjectValue;
  final DateTime? lastPaymentDate;

  ClientDetails({
    required this.client,
    required this.projects,
    required this.transactions,
    required this.pendingPayments,
    required this.totalReceived,
    required this.totalExpenses,
    required this.profit,
    required this.totalPending,
    required this.overdueAmount,
    required this.ltv,
    required this.averageProjectValue,
    required this.lastPaymentDate,
  });
}

final clientDetailsProvider = FutureProvider.family<ClientDetails?, String>((ref, id) async {
  final clientRepo = ref.watch(clientRepositoryProvider);
  final projectRepo = ref.watch(projectRepositoryProvider);

  final client = await clientRepo.getClientById(id);
  if (client == null) return null;

  final allProjects = await projectRepo.getProjects();
  final projects = allProjects.where((p) => p.clientId == id && p.deletedAt == null).toList();

  final allTx = await ref.watch(filteredTransactionsProvider.future);
  final transactions = allTx.where((tx) => tx.linkedClientId == id && tx.deletedAt == null).toList();
  
  final allPp = await ref.watch(pendingPaymentsProvider.future);
  final pendingPayments = allPp.where((pp) => pp.linkedClientId == id && pp.deletedAt == null).toList();

  final totalReceived = transactions
      .where((tx) => tx.type == 'income' || tx.moneyAction == 'client_payment')
      .fold(0.0, (sum, tx) => sum + tx.amount);
      
  final totalExpenses = transactions
      .where((tx) => tx.type == 'expense')
      .fold(0.0, (sum, tx) => sum + tx.amount);
      
  final profit = totalReceived - totalExpenses;

  final totalPending = pendingPayments
      .where((pp) => pp.type == 'receivable' && pp.status != 'paid' && pp.status != 'settled')
      .fold(0.0, (sum, pp) => sum + (pp.remainingAmount ?? pp.amount));

  final overdueAmount = pendingPayments
      .where((pp) => pp.type == 'receivable' && pp.status != 'paid' && pp.status != 'settled' && pp.dueDate.isBefore(DateTime.now()))
      .fold(0.0, (sum, pp) => sum + (pp.remainingAmount ?? pp.amount));

  final ltv = totalReceived + totalPending;
  final averageProjectValue = projects.isNotEmpty ? (totalReceived / projects.length) : 0.0;

  DateTime? lastPaymentDate;
  final incomeTxns = transactions.where((tx) => tx.type == 'income' || tx.moneyAction == 'client_payment').toList();
  if (incomeTxns.isNotEmpty) {
    incomeTxns.sort((a, b) => b.date.compareTo(a.date));
    lastPaymentDate = incomeTxns.first.date;
  }

  return ClientDetails(
    client: client,
    projects: projects,
    transactions: transactions,
    pendingPayments: pendingPayments,
    totalReceived: totalReceived,
    totalExpenses: totalExpenses,
    profit: profit,
    totalPending: totalPending,
    overdueAmount: overdueAmount,
    ltv: ltv,
    averageProjectValue: averageProjectValue,
    lastPaymentDate: lastPaymentDate,
  );
});
