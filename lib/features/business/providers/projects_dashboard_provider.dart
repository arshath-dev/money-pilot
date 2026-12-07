import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../data/models/project_model.dart';
import '../../../data/models/client_model.dart';
import '../../transactions/providers/transactions_provider.dart';
import '../../pending/providers/pending_payments_provider.dart';
import 'clients_provider.dart';
import 'projects_provider.dart';

class ProjectDashboardItem {
  final ProjectModel project;
  final ClientModel? client;
  final double totalReceived;
  final double totalExpenses;
  final double profit;
  final double pendingReceivable;

  ProjectDashboardItem({
    required this.project,
    this.client,
    required this.totalReceived,
    required this.totalExpenses,
    required this.profit,
    required this.pendingReceivable,
  });
}

class ProjectsDashboardData {
  final List<ProjectDashboardItem> items;
  final int activeProjects;
  final double totalRevenue;
  final double totalExpenses;
  final double netProfit;
  final double totalPendingPayments;

  ProjectsDashboardData({
    required this.items,
    required this.activeProjects,
    required this.totalRevenue,
    required this.totalExpenses,
    required this.netProfit,
    required this.totalPendingPayments,
  });
}

final projectsDashboardProvider = FutureProvider<ProjectsDashboardData>((ref) async {
  // Watching the shared list providers (rather than hitting the repositories
  // directly) means this dashboard automatically refreshes whenever a client,
  // project, transaction, or pending payment is added/edited/deleted anywhere
  // in the app invalidates those providers.
  final allProjects = await ref.watch(projectsProvider.future);
  final allClients = await ref.watch(clientsProvider.future);
  final allTx = await ref.watch(transactionsProvider.future); // already filters deletedAt.isNull()
  final allPp = await ref.watch(pendingPaymentsProvider.future); // already filters deletedAt.isNull()

  List<ProjectDashboardItem> items = [];
  double totalRevenue = 0.0;
  double totalExpenses = 0.0;
  double totalPending = 0.0;
  int activeCount = 0;

  for (var project in allProjects) {
    if (project.status == 'active') activeCount++;

    final client = allClients.where((c) => c.id == project.clientId).firstOrNull;
    final projectTx = allTx.where((tx) => tx.linkedProjectId == project.id).toList();
    final projectPp = allPp.where((pp) => pp.linkedProjectId == project.id && pp.type == 'receivable' && pp.status != 'paid' && pp.status != 'settled').toList();

    double received = projectTx
        .where((tx) => tx.type == 'income' || tx.moneyAction == 'client_payment')
        .fold(0.0, (sum, tx) => sum + tx.amount);
        
    double expenses = projectTx
        .where((tx) => tx.type == 'expense' || tx.moneyAction == 'business_expense' || tx.moneyAction == 'project_expense')
        .fold(0.0, (sum, tx) => sum + tx.amount);
        
    double pending = projectPp.fold(0.0, (sum, pp) => sum + (pp.remainingAmount ?? pp.amount));
    
    double profit = received - expenses;

    items.add(ProjectDashboardItem(
      project: project,
      client: client,
      totalReceived: received,
      totalExpenses: expenses,
      profit: profit,
      pendingReceivable: pending,
    ));

    totalRevenue += received;
    totalExpenses += expenses;
    totalPending += pending;
  }

  // Sort items by updated date by default
  items.sort((a, b) => b.project.updatedAt.compareTo(a.project.updatedAt));

  return ProjectsDashboardData(
    items: items,
    activeProjects: activeCount,
    totalRevenue: totalRevenue,
    totalExpenses: totalExpenses,
    netProfit: totalRevenue - totalExpenses,
    totalPendingPayments: totalPending,
  );
});
