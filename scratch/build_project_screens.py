import os

projects_screen = '''import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fluentui_system_icons/fluentui_system_icons.dart';

import '../../../core/theme/app_colors_extension.dart';
import '../../../core/utils/currency_formatter.dart';
import '../providers/projects_provider.dart';
import '../providers/clients_provider.dart';
import '../../transactions/providers/transactions_provider.dart';
import '../../pending/providers/pending_payment_provider.dart';
import '../../../data/models/project_model.dart';
import 'business_dashboard_screen.dart';
import 'project_details_screen.dart';

class ProjectsScreen extends ConsumerStatefulWidget {
  const ProjectsScreen({super.key});

  @override
  ConsumerState<ProjectsScreen> createState() => _ProjectsScreenState();
}

class _ProjectsScreenState extends ConsumerState<ProjectsScreen> {
  String _searchQuery = '';
  String _filter = 'All'; // All, Active, Completed, Pending Payment, Archived

  @override
  Widget build(BuildContext context) {
    final projectsAsync = ref.watch(projectsProvider);
    final clientsAsync = ref.watch(clientsProvider);
    final txnsAsync = ref.watch(transactionsProvider);
    final pendingAsync = ref.watch(pendingPaymentsProvider);

    return Scaffold(
      backgroundColor: context.appColors.background,
      appBar: AppBar(
        backgroundColor: context.appColors.surface,
        title: Text('Projects', style: TextStyle(color: context.appColors.textPrimary)),
        iconTheme: IconThemeData(color: context.appColors.textPrimary),
      ),
      body: projectsAsync.when(
        data: (projects) {
          final clients = clientsAsync.value ?? [];
          final txns = txnsAsync.value ?? [];
          final pendings = pendingAsync.value ?? [];

          var filtered = projects.where((p) {
            final matchesSearch = p.title.toLowerCase().contains(_searchQuery.toLowerCase());
            
            final projectPendings = pendings.where((pend) => pend.linkedProjectId == p.id && pend.status != 'paid');
            final isArchived = p.deletedAt != null;
            final isCompleted = p.status.toLowerCase() == 'completed';
            
            bool matchesFilter = true;
            if (_filter == 'Active') matchesFilter = !isArchived && !isCompleted;
            else if (_filter == 'Completed') matchesFilter = isCompleted && !isArchived;
            else if (_filter == 'Pending Payment') matchesFilter = projectPendings.isNotEmpty && !isArchived;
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
                        hintText: 'Search projects...',
                        prefixIcon: Icon(FluentIcons.search_24_regular, color: context.appColors.textSecondary),
                      ),
                      onChanged: (val) => setState(() => _searchQuery = val),
                    ),
                    const SizedBox(height: 12),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: ['All', 'Active', 'Completed', 'Pending Payment', 'Archived'].map((f) {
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
                        child: Text('No projects found.', style: TextStyle(color: context.appColors.textSecondary)),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: filtered.length,
                        itemBuilder: (context, index) {
                          final project = filtered[index];
                          final client = clients.where((c) => c.id == project.clientId).firstOrNull;
                          
                          // Calculate totals
                          final projectTxns = txns.where((t) => t.linkedProjectId == project.id).toList();
                          final projectPendings = pendings.where((p) => p.linkedProjectId == project.id).toList();
                          
                          double received = 0;
                          double expenses = 0;
                          double pendingAmount = 0;
                          
                          for (var t in projectTxns) {
                            if (t.amount > 0 && t.type == 'income') received += t.amount;
                            if (t.amount > 0 && t.type == 'expense') expenses += t.amount;
                          }
                          for (var p in projectPendings) {
                            if (p.status != 'paid') {
                              if (p.type == 'receivable') pendingAmount += p.amount;
                              else if (p.type == 'payable') pendingAmount -= p.amount;
                            }
                          }
                          
                          final profit = received - expenses;

                          return GestureDetector(
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(builder: (_) => ProjectDetailsScreen(project: project)),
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
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.all(12),
                                        decoration: BoxDecoration(
                                          color: context.appColors.primary.withOpacity(0.1),
                                          borderRadius: BorderRadius.circular(12),
                                        ),
                                        child: Icon(FluentIcons.briefcase_24_regular, color: context.appColors.primary),
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              project.title,
                                              style: TextStyle(
                                                color: context.appColors.textPrimary,
                                                fontSize: 16,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                            if (client != null)
                                              Text(
                                                client.name,
                                                style: TextStyle(
                                                  color: context.appColors.textSecondary,
                                                  fontSize: 13,
                                                ),
                                              ),
                                          ],
                                        ),
                                      ),
                                      _buildStatusBadge(context, project.status, project.deletedAt != null),
                                    ],
                                  ),
                                  const SizedBox(height: 16),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      _buildMiniStat(context, 'Budget', CurrencyFormatter.format(project.budgetAmount), context.appColors.textPrimary),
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
          showAddEditProjectDialog(context, ref, null);
        },
        backgroundColor: context.appColors.primary,
        foregroundColor: Colors.white,
        child: const Icon(FluentIcons.add_24_regular),
      ),
    );
  }

  Widget _buildStatusBadge(BuildContext context, String status, bool isArchived) {
    if (isArchived) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: context.appColors.textSecondary.withOpacity(0.1),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text('Archived', style: TextStyle(color: context.appColors.textSecondary, fontSize: 12)),
      );
    }
    
    Color color;
    if (status.toLowerCase() == 'completed') color = context.appColors.income;
    else if (status.toLowerCase() == 'active') color = context.appColors.primary;
    else color = context.appColors.textSecondary;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        status.toUpperCase(),
        style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.bold),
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

project_details_screen = '''import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fluentui_system_icons/fluentui_system_icons.dart';

import '../../../core/theme/app_colors_extension.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../data/models/project_model.dart';
import '../../transactions/providers/transactions_provider.dart';
import '../../pending/providers/pending_payment_provider.dart';
import 'business_dashboard_screen.dart'; // for showAddEditProjectDialog
import '../../transactions/screens/add_transaction_screen.dart';
import '../../pending/screens/add_pending_payment_screen.dart';
import '../../../data/repositories/providers.dart';
import '../providers/projects_provider.dart';

class ProjectDetailsScreen extends ConsumerStatefulWidget {
  final ProjectModel project;
  const ProjectDetailsScreen({super.key, required this.project});

  @override
  ConsumerState<ProjectDetailsScreen> createState() => _ProjectDetailsScreenState();
}

class _ProjectDetailsScreenState extends ConsumerState<ProjectDetailsScreen> {
  @override
  Widget build(BuildContext context) {
    final txnsAsync = ref.watch(transactionsProvider);
    final pendingAsync = ref.watch(pendingPaymentsProvider);

    final txns = txnsAsync.value ?? [];
    final pendings = pendingAsync.value ?? [];

    final projectTxns = txns.where((t) => t.linkedProjectId == widget.project.id).toList();
    final projectPendings = pendings.where((p) => p.linkedProjectId == widget.project.id).toList();

    double received = 0;
    double expenses = 0;
    double pendingAmount = 0;
    
    for (var t in projectTxns) {
      if (t.amount > 0 && t.type == 'income') received += t.amount;
      if (t.amount > 0 && t.type == 'expense') expenses += t.amount;
    }
    for (var p in projectPendings) {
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
          title: Text(widget.project.title, style: TextStyle(color: context.appColors.textPrimary)),
          iconTheme: IconThemeData(color: context.appColors.textPrimary),
          actions: [
            IconButton(
              icon: Icon(FluentIcons.checkmark_24_regular, color: context.appColors.income),
              onPressed: () => _markCompleted(context, ref),
            ),
            IconButton(
              icon: Icon(FluentIcons.edit_24_regular, color: context.appColors.textPrimary),
              onPressed: () {
                showAddEditProjectDialog(context, ref, widget.project);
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
            _buildSummaryTab(profit, received, expenses, pendingAmount),
            _buildTransactionsTab(projectTxns),
            _buildPendingTab(projectPendings),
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

  Future<void> _markCompleted(BuildContext context, WidgetRef ref) async {
    final repo = ref.read(projectRepositoryProvider);
    await repo.updateProject(widget.project.copyWith(
      status: 'completed',
      updatedAt: DateTime.now(),
    ));
    ref.invalidate(projectsProvider);
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Project marked as completed', style: TextStyle(color: Colors.white)), backgroundColor: context.appColors.income));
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
                Navigator.push(context, MaterialPageRoute(builder: (_) => const AddTransactionScreen(initialMoneyAction: 'normalIncome'))); 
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

  Widget _buildSummaryTab(double profit, double received, double expenses, double pendingAmount) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Row(
          children: [
            Expanded(child: _buildSummaryCard('Budget', widget.project.budgetAmount, context.appColors.textPrimary)),
            const SizedBox(width: 16),
            Expanded(child: _buildSummaryCard('Profit', profit, profit >= 0 ? context.appColors.income : context.appColors.expense)),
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
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(child: _buildSummaryCard('Pending', pendingAmount, pendingAmount > 0 ? context.appColors.warning : context.appColors.textSecondary)),
            const SizedBox(width: 16),
            const Expanded(child: SizedBox()),
          ],
        ),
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

with open(r'lib/features/business/screens/projects_screen.dart', 'w', encoding='utf-8') as f:
    f.write(projects_screen)

with open(r'lib/features/business/screens/project_details_screen.dart', 'w', encoding='utf-8') as f:
    f.write(project_details_screen)

print("Generated projects_screen and project_details_screen")
