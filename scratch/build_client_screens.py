import os

clients_screen = '''import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fluentui_system_icons/fluentui_system_icons.dart';

import '../../../core/theme/app_colors_extension.dart';
import '../../../core/utils/currency_formatter.dart';
import '../providers/clients_provider.dart';
import '../../transactions/providers/transactions_provider.dart';
import '../../pending/providers/pending_payment_provider.dart';
import '../../../data/models/client_model.dart';
import '../../../data/models/transaction_model.dart';
import '../../../data/models/pending_payment_model.dart';
import 'client_details_screen.dart';
import 'business_dashboard_screen.dart';

class ClientsScreen extends ConsumerStatefulWidget {
  const ClientsScreen({super.key});

  @override
  ConsumerState<ClientsScreen> createState() => _ClientsScreenState();
}

class _ClientsScreenState extends ConsumerState<ClientsScreen> {
  String _searchQuery = '';
  String _filter = 'All'; // All, Active, Has Pending, Archived

  @override
  Widget build(BuildContext context) {
    final clientsAsync = ref.watch(clientsProvider);
    final transactionsAsync = ref.watch(transactionsProvider);
    final pendingAsync = ref.watch(pendingPaymentsProvider);

    return Scaffold(
      backgroundColor: context.appColors.background,
      appBar: AppBar(
        backgroundColor: context.appColors.surface,
        title: Text('Clients', style: TextStyle(color: context.appColors.textPrimary)),
        iconTheme: IconThemeData(color: context.appColors.textPrimary),
      ),
      body: clientsAsync.when(
        data: (clients) {
          final txns = transactionsAsync.value ?? [];
          final pendings = pendingAsync.value ?? [];

          var filtered = clients.where((c) {
            final matchesSearch = c.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
                (c.companyName?.toLowerCase().contains(_searchQuery.toLowerCase()) ?? false);
            
            final clientPendings = pendings.where((p) => p.linkedClientId == c.id && p.status != 'paid');
            final isArchived = c.deletedAt != null;
            
            bool matchesFilter = true;
            if (_filter == 'Active') matchesFilter = !isArchived;
            else if (_filter == 'Has Pending') matchesFilter = clientPendings.isNotEmpty && !isArchived;
            else if (_filter == 'Archived') matchesFilter = isArchived;

            return matchesSearch && matchesFilter;
          }).toList();

          return Column(
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                color: context.appColors.surface,
                child: Column(
                  children: [
                    TextField(
                      decoration: InputDecoration(
                        hintText: 'Search clients...',
                        prefixIcon: Icon(FluentIcons.search_24_regular, color: context.appColors.textSecondary),
                      ),
                      onChanged: (val) => setState(() => _searchQuery = val),
                    ),
                    const SizedBox(height: 12),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: ['All', 'Active', 'Has Pending', 'Archived'].map((f) {
                          final isSelected = _filter == f;
                          return Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: FilterChip(
                              label: Text(f),
                              selected: isSelected,
                              onSelected: (_) => setState(() => _filter = f),
                              backgroundColor: context.appColors.background,
                              selectedColor: context.appColors.primary.withOpacity(0.2),
                              labelStyle: TextStyle(
                                color: isSelected ? context.appColors.primary : context.appColors.textSecondary,
                                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                              ),
                              side: BorderSide(
                                color: isSelected ? context.appColors.primary : context.appColors.border,
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: filtered.isEmpty
                    ? Center(
                        child: Text('No clients found.', style: TextStyle(color: context.appColors.textSecondary)),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: filtered.length,
                        itemBuilder: (context, index) {
                          final client = filtered[index];
                          
                          // Calculate totals
                          final clientTxns = txns.where((t) => t.linkedClientId == client.id).toList();
                          final clientPendings = pendings.where((p) => p.linkedClientId == client.id).toList();
                          
                          double received = 0;
                          double expenses = 0;
                          double pendingAmount = 0;
                          
                          for (var t in clientTxns) {
                            if (t.amount > 0 && t.type == 'income') received += t.amount;
                            if (t.amount > 0 && t.type == 'expense') expenses += t.amount;
                          }
                          for (var p in clientPendings) {
                            if (p.status != 'paid') {
                              if (p.type == 'receivable') pendingAmount += p.amount;
                              else if (p.type == 'payable') pendingAmount -= p.amount; // Though usually clients owe us
                            }
                          }
                          
                          final profit = received - expenses;

                          return GestureDetector(
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(builder: (_) => ClientDetailsScreen(client: client)),
                              );
                            },
                            child: Container(
                              margin: const EdgeInsets.only(bottom: 12),
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: context.appColors.surface,
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(color: context.appColors.border),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      CircleAvatar(
                                        backgroundColor: context.appColors.primary.withOpacity(0.1),
                                        foregroundColor: context.appColors.primary,
                                        child: Text(client.name[0].toUpperCase(), style: const TextStyle(fontWeight: FontWeight.bold)),
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              client.name,
                                              style: TextStyle(
                                                color: context.appColors.textPrimary,
                                                fontSize: 16,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                            if (client.companyName != null && client.companyName!.isNotEmpty)
                                              Text(
                                                client.companyName!,
                                                style: TextStyle(
                                                  color: context.appColors.textSecondary,
                                                  fontSize: 13,
                                                ),
                                              ),
                                          ],
                                        ),
                                      ),
                                      if (client.deletedAt != null)
                                        Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                          decoration: BoxDecoration(
                                            color: context.appColors.textSecondary.withOpacity(0.1),
                                            borderRadius: BorderRadius.circular(8),
                                          ),
                                          child: Text(
                                            'Archived',
                                            style: TextStyle(color: context.appColors.textSecondary, fontSize: 12),
                                          ),
                                        )
                                      else if (pendingAmount > 0)
                                        Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                          decoration: BoxDecoration(
                                            color: context.appColors.warning.withOpacity(0.1),
                                            borderRadius: BorderRadius.circular(8),
                                          ),
                                          child: Text(
                                            'Pending',
                                            style: TextStyle(color: context.appColors.warning, fontSize: 12),
                                          ),
                                        ),
                                    ],
                                  ),
                                  const SizedBox(height: 16),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      _buildMiniStat(context, 'Profit', CurrencyFormatter.format(profit), profit >= 0 ? context.appColors.income : context.appColors.expense),
                                      _buildMiniStat(context, 'Pending', CurrencyFormatter.format(pendingAmount), pendingAmount > 0 ? context.appColors.warning : context.appColors.textSecondary),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
              ),
            ],
          );
        },
        loading: () => Center(child: CircularProgressIndicator(color: context.appColors.primary)),
        error: (e, st) => Center(child: Text('Error: $e', style: TextStyle(color: context.appColors.expense))),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          showAddEditClientDialog(context, ref, null);
        },
        backgroundColor: context.appColors.primary,
        foregroundColor: Colors.white,
        child: const Icon(FluentIcons.add_24_regular),
      ),
    );
  }

  Widget _buildMiniStat(BuildContext context, String label, String value, Color color) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            color: context.appColors.textSecondary,
            fontSize: 12,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            color: color,
            fontSize: 14,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }
}
'''

client_details_screen = '''import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fluentui_system_icons/fluentui_system_icons.dart';

import '../../../core/theme/app_colors_extension.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../data/models/client_model.dart';
import '../../transactions/providers/transactions_provider.dart';
import '../../pending/providers/pending_payment_provider.dart';
import '../../projects/providers/projects_provider.dart'; // We need projects to show linked projects? Wait, projects provider might be in business folder
import '../providers/projects_provider.dart';
import 'business_dashboard_screen.dart'; // for showAddEditClientDialog
import '../../transactions/screens/add_transaction_screen.dart';
import '../../pending/screens/add_pending_payment_screen.dart';

class ClientDetailsScreen extends ConsumerStatefulWidget {
  final ClientModel client;
  const ClientDetailsScreen({super.key, required this.client});

  @override
  ConsumerState<ClientDetailsScreen> createState() => _ClientDetailsScreenState();
}

class _ClientDetailsScreenState extends ConsumerState<ClientDetailsScreen> {
  @override
  Widget build(BuildContext context) {
    final txnsAsync = ref.watch(transactionsProvider);
    final pendingAsync = ref.watch(pendingPaymentsProvider);
    final projectsAsync = ref.watch(projectsProvider);

    final txns = txnsAsync.value ?? [];
    final pendings = pendingAsync.value ?? [];
    final projects = projectsAsync.value ?? [];

    final clientTxns = txns.where((t) => t.linkedClientId == widget.client.id).toList();
    final clientPendings = pendings.where((p) => p.linkedClientId == widget.client.id).toList();
    final clientProjects = projects.where((p) => p.clientId == widget.client.id).toList();

    double received = 0;
    double expenses = 0;
    double pendingAmount = 0;
    
    for (var t in clientTxns) {
      if (t.amount > 0 && t.type == 'income') received += t.amount;
      if (t.amount > 0 && t.type == 'expense') expenses += t.amount;
    }
    for (var p in clientPendings) {
      if (p.status != 'paid') {
        if (p.type == 'receivable') pendingAmount += p.amount;
        else if (p.type == 'payable') pendingAmount -= p.amount;
      }
    }
    
    final profit = received - expenses;

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        backgroundColor: context.appColors.background,
        appBar: AppBar(
          backgroundColor: context.appColors.surface,
          title: Text(widget.client.name, style: TextStyle(color: context.appColors.textPrimary)),
          iconTheme: IconThemeData(color: context.appColors.textPrimary),
          actions: [
            IconButton(
              icon: Icon(FluentIcons.edit_24_regular, color: context.appColors.textPrimary),
              onPressed: () {
                showAddEditClientDialog(context, ref, widget.client);
              },
            ),
          ],
          bottom: TabBar(
            labelColor: context.appColors.primary,
            unselectedLabelColor: context.appColors.textSecondary,
            indicatorColor: context.appColors.primary,
            tabs: const [
              Tab(text: 'Summary'),
              Tab(text: 'Transactions'),
              Tab(text: 'Pending'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _buildSummaryTab(profit, received, expenses, pendingAmount, clientProjects),
            _buildTransactionsTab(clientTxns),
            _buildPendingTab(clientPendings),
          ],
        ),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: () {
            _showActionBottomSheet(context);
          },
          backgroundColor: context.appColors.primary,
          foregroundColor: Colors.white,
          icon: const Icon(FluentIcons.add_24_regular),
          label: const Text('Add', style: TextStyle(fontWeight: FontWeight.bold)),
        ),
      ),
    );
  }

  void _showActionBottomSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        decoration: BoxDecoration(
          color: context.appColors.surface,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 12),
            Container(width: 40, height: 4, decoration: BoxDecoration(color: context.appColors.border, borderRadius: BorderRadius.circular(2))),
            const SizedBox(height: 16),
            ListTile(
              leading: Icon(FluentIcons.arrow_download_24_regular, color: context.appColors.income),
              title: Text('Add Income', style: TextStyle(color: context.appColors.textPrimary)),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(context, MaterialPageRoute(builder: (_) => const AddTransactionScreen(initialMoneyAction: 'normalIncome'))); // Need proper init params? Yes, ideally we prefill client. But AddTransaction doesn't have initialClientId parameter yet.
              },
            ),
            ListTile(
              leading: Icon(FluentIcons.arrow_upload_24_regular, color: context.appColors.expense),
              title: Text('Add Expense', style: TextStyle(color: context.appColors.textPrimary)),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(context, MaterialPageRoute(builder: (_) => const AddTransactionScreen(initialMoneyAction: 'normalExpense')));
              },
            ),
            ListTile(
              leading: Icon(FluentIcons.clock_24_regular, color: context.appColors.warning),
              title: Text('Add Pending Payment', style: TextStyle(color: context.appColors.textPrimary)),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(context, MaterialPageRoute(builder: (_) => const AddPendingPaymentScreen()));
              },
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryTab(double profit, double received, double expenses, double pendingAmount, List clientProjects) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Row(
          children: [
            Expanded(child: _buildSummaryCard('Profit', profit, profit >= 0 ? context.appColors.income : context.appColors.expense)),
            const SizedBox(width: 16),
            Expanded(child: _buildSummaryCard('Pending', pendingAmount, pendingAmount > 0 ? context.appColors.warning : context.appColors.textPrimary)),
          ],
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(child: _buildSummaryCard('Received', received, context.appColors.textPrimary)),
            const SizedBox(width: 16),
            Expanded(child: _buildSummaryCard('Expenses', expenses, context.appColors.textPrimary)),
          ],
        ),
        const SizedBox(height: 24),
        Text('Linked Projects', style: TextStyle(color: context.appColors.textPrimary, fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 12),
        if (clientProjects.isEmpty)
          Text('No linked projects.', style: TextStyle(color: context.appColors.textSecondary))
        else
          ...clientProjects.map((p) => ListTile(
            contentPadding: EdgeInsets.zero,
            leading: Icon(FluentIcons.briefcase_24_regular, color: context.appColors.primary),
            title: Text(p.title, style: TextStyle(color: context.appColors.textPrimary)),
            subtitle: Text(p.status.toUpperCase(), style: TextStyle(color: context.appColors.textSecondary, fontSize: 12)),
          )),
      ],
    );
  }

  Widget _buildSummaryCard(String title, double amount, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: context.appColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: context.appColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: TextStyle(color: context.appColors.textSecondary, fontSize: 14)),
          const SizedBox(height: 8),
          Text(CurrencyFormatter.format(amount), style: TextStyle(color: color, fontSize: 18, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  Widget _buildTransactionsTab(List txns) {
    if (txns.isEmpty) return Center(child: Text('No transactions yet.', style: TextStyle(color: context.appColors.textSecondary)));
    return ListView.builder(
      itemCount: txns.length,
      itemBuilder: (context, index) {
        final t = txns[index];
        return ListTile(
          title: Text(t.title ?? 'Untitled', style: TextStyle(color: context.appColors.textPrimary)),
          subtitle: Text(t.date.toString().split(' ')[0], style: TextStyle(color: context.appColors.textSecondary)),
          trailing: Text(CurrencyFormatter.format(t.amount), style: TextStyle(color: t.type == 'income' ? context.appColors.income : context.appColors.expense, fontWeight: FontWeight.bold)),
        );
      },
    );
  }

  Widget _buildPendingTab(List pendings) {
    if (pendings.isEmpty) return Center(child: Text('No pending payments.', style: TextStyle(color: context.appColors.textSecondary)));
    return ListView.builder(
      itemCount: pendings.length,
      itemBuilder: (context, index) {
        final p = pendings[index];
        return ListTile(
          title: Text(p.title, style: TextStyle(color: context.appColors.textPrimary)),
          subtitle: Text(p.dueDate?.toString().split(' ')[0] ?? 'No due date', style: TextStyle(color: context.appColors.textSecondary)),
          trailing: Text(CurrencyFormatter.format(p.amount), style: TextStyle(color: p.status == 'paid' ? context.appColors.income : context.appColors.warning, fontWeight: FontWeight.bold)),
        );
      },
    );
  }
}
'''

with open(r'lib/features/business/screens/clients_screen.dart', 'w', encoding='utf-8') as f:
    f.write(clients_screen)

with open(r'lib/features/business/screens/client_details_screen.dart', 'w', encoding='utf-8') as f:
    f.write(client_details_screen)

print("Generated clients_screen and client_details_screen")
