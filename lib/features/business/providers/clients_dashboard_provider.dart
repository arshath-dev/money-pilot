import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../data/models/client_model.dart';
import '../../../data/repositories/providers.dart';

class ClientDashboardItem {
  final ClientModel client;
  final double totalReceived;
  final double pendingReceivable;
  final int projectCount;
  final DateTime? lastPaymentDate;
  final DateTime? lastActivityDate;

  ClientDashboardItem({
    required this.client,
    required this.totalReceived,
    required this.pendingReceivable,
    required this.projectCount,
    this.lastPaymentDate,
    this.lastActivityDate,
  });
}

class ClientsDashboardData {
  final List<ClientDashboardItem> items;
  final int totalClients;
  final int activeClients;
  final double totalPendingReceivables;
  final double totalClientRevenue;

  ClientsDashboardData({
    required this.items,
    required this.totalClients,
    required this.activeClients,
    required this.totalPendingReceivables,
    required this.totalClientRevenue,
  });
}

final clientsDashboardProvider = FutureProvider<ClientsDashboardData>((ref) async {
  final clientRepo = ref.watch(clientRepositoryProvider);
  final projectRepo = ref.watch(projectRepositoryProvider);
  final txRepo = ref.watch(transactionRepositoryProvider);
  final ppRepo = ref.watch(pendingPaymentRepositoryProvider);

  final clients = await clientRepo.getClients();
  final allProjects = await projectRepo.getProjects();
  final allTx = await txRepo.getTransactions(); // already filters deletedAt.isNull()
  final allPp = await ppRepo.getPendingPayments(); // already filters deletedAt.isNull()

  List<ClientDashboardItem> items = [];
  double totalRevenue = 0.0;
  double totalPending = 0.0;
  int activeCount = 0;

  for (var client in clients) {
    if (client.status == 'active') activeCount++;

    final clientProjects = allProjects.where((p) => p.clientId == client.id).toList();
    final clientTx = allTx.where((tx) => tx.linkedClientId == client.id).toList();
    final clientPp = allPp.where((pp) => pp.linkedClientId == client.id && pp.type == 'receivable' && pp.status != 'paid' && pp.status != 'settled').toList();

    double received = clientTx
        .where((tx) => tx.type == 'income' || tx.moneyAction == 'client_payment')
        .fold(0.0, (sum, tx) => sum + tx.amount);
        
    double pending = clientPp.fold(0.0, (sum, pp) => sum + (pp.remainingAmount ?? pp.amount));

    DateTime? lastPayment;
    final payments = clientTx.where((tx) => tx.type == 'income' || tx.moneyAction == 'client_payment').toList();
    if (payments.isNotEmpty) {
      payments.sort((a, b) => b.date.compareTo(a.date));
      lastPayment = payments.first.date;
    }

    DateTime? lastActivity;
    if (clientTx.isNotEmpty) {
      final sortedTx = List.of(clientTx)..sort((a, b) => b.date.compareTo(a.date));
      lastActivity = sortedTx.first.date;
    }

    items.add(ClientDashboardItem(
      client: client,
      totalReceived: received,
      pendingReceivable: pending,
      projectCount: clientProjects.length,
      lastPaymentDate: lastPayment,
      lastActivityDate: lastActivity ?? client.updatedAt,
    ));

    totalRevenue += received;
    totalPending += pending;
  }

  // Sort items by name by default
  items.sort((a, b) => a.client.name.compareTo(b.client.name));

  return ClientsDashboardData(
    items: items,
    totalClients: clients.length,
    activeClients: activeCount,
    totalPendingReceivables: totalPending,
    totalClientRevenue: totalRevenue,
  );
});
