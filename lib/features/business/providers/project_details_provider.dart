import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../data/models/project_model.dart';
import '../../../data/models/transaction_model.dart';
import '../../../data/models/pending_payment_model.dart';
import '../../../data/repositories/providers.dart';

class ProjectDetails {
  final ProjectModel project;
  final List<TransactionModel> transactions;
  final List<PendingPaymentModel> pendingPayments;
  final double totalIncome;
  final double totalExpense;
  final double totalPending;
  final double profit;
  final double? roiPercent;

  ProjectDetails({
    required this.project,
    required this.transactions,
    required this.pendingPayments,
    required this.totalIncome,
    required this.totalExpense,
    required this.totalPending,
    required this.profit,
    required this.roiPercent,
  });
}

final projectDetailsProvider = FutureProvider.family<ProjectDetails?, String>((ref, id) async {
  final projectRepo = ref.watch(projectRepositoryProvider);
  final txRepo = ref.watch(transactionRepositoryProvider);
  final ppRepo = ref.watch(pendingPaymentRepositoryProvider);

  final project = await projectRepo.getProjectById(id);
  if (project == null) return null;

  final allTx = await txRepo.getTransactions();
  final transactions = allTx.where((tx) => tx.linkedProjectId == id).toList();
  
  final allPp = await ppRepo.getPendingPayments();
  final pendingPayments = allPp.where((pp) => pp.linkedProjectId == id).toList();

  final totalIncome = transactions
      .where((tx) => tx.type == 'income' || tx.moneyAction == 'client_payment')
      .fold(0.0, (sum, tx) => sum + tx.amount);
      
  final totalExpense = transactions
      .where((tx) => tx.type == 'expense' || tx.moneyAction == 'business_expense' || tx.moneyAction == 'project_expense')
      .fold(0.0, (sum, tx) => sum + tx.amount);

  final totalPending = pendingPayments
      .where((pp) => pp.type == 'receivable' && pp.status != 'paid' && pp.status != 'settled')
      .fold(0.0, (sum, pp) => sum + (pp.remainingAmount ?? pp.amount));

  final profit = totalIncome - totalExpense;
  final roiPercent = totalExpense > 0 ? (profit / totalExpense) * 100 : null;

  return ProjectDetails(
    project: project,
    transactions: transactions,
    pendingPayments: pendingPayments,
    totalIncome: totalIncome,
    totalExpense: totalExpense,
    totalPending: totalPending,
    profit: profit,
    roiPercent: roiPercent,
  );
});
