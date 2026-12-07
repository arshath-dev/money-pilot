import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:fluentui_system_icons/fluentui_system_icons.dart';
import 'package:intl/intl.dart';
import '../../../core/theme/app_colors_extension.dart';

import '../../../data/repositories/providers.dart';
import '../providers/client_details_provider.dart';
import '../providers/clients_provider.dart';
import '../providers/business_analytics_provider.dart';
import '../widgets/project_picker_bottom_sheet.dart';
import '../../notes/widgets/linked_notes_widget.dart';
import '../widgets/linked_followups_widget.dart';
import '../../../core/utils/currency_formatter.dart';

class ClientDetailsScreen extends ConsumerWidget {
  final String clientId;
  const ClientDetailsScreen({super.key, required this.clientId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final detailsAsync = ref.watch(clientDetailsProvider(clientId));
    final colors = context.appColors;

    return Scaffold(
      backgroundColor: colors.background,
      appBar: AppBar(
        backgroundColor: colors.surface,
        title: const Text('Client Details', style: TextStyle(fontWeight: FontWeight.w600)),
        actions: [
          PopupMenuButton<String>(
            icon: Icon(FluentIcons.more_vertical_24_regular, color: colors.textPrimary),
            onSelected: (val) {
              if (val == 'edit') context.push('/clients/edit/$clientId');
              if (val == 'delete') _confirmDelete(context, ref);
            },
            itemBuilder: (context) => [
              const PopupMenuItem(value: 'edit', child: Text('Edit Client')),
              PopupMenuItem(value: 'delete', child: Text('Delete Client', style: TextStyle(color: colors.expense))),
            ],
          ),
        ],
      ),
      body: detailsAsync.when(
        skipLoadingOnReload: true,
        data: (details) {
          if (details == null) return Center(child: Text('Client not found', style: TextStyle(color: colors.textSecondary)));
          final c = details.client;
          return CustomScrollView(
            slivers: [
              // Header
              SliverToBoxAdapter(
                child: Container(
                  color: colors.surface,
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: colors.primary.withValues(alpha: 0.1),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(FluentIcons.building_24_regular, color: colors.primary, size: 48),
                      ),
                      const SizedBox(height: 16),
                      Text(c.name, style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold)),
                      if (c.companyName != null && c.companyName!.isNotEmpty)
                        Text(c.companyName!, style: TextStyle(color: colors.textSecondary, fontSize: 16)),
                      const SizedBox(height: 8),
                      _buildStatusBadge(context, c.status),
                      
                      const SizedBox(height: 24),
                      // Quick Actions
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            _buildActionButton(context, 'Record Payment', FluentIcons.money_24_regular, () {
                              ProjectPickerBottomSheet.show(context, c.id, (projectId) {
                                context.push('/add-transaction?type=income&moneyAction=client_payment&linkedProjectId=$projectId&linkedClientId=${c.id}&lifeArea=Business');
                              });
                            }),
                            const SizedBox(width: 12),
                            _buildActionButton(context, 'Add Project', FluentIcons.briefcase_24_regular, () {
                              context.push('/projects/add?clientId=${c.id}');
                            }),
                            const SizedBox(width: 12),
                            _buildActionButton(context, 'Add Pending Receivable', FluentIcons.clock_24_regular, () {
                              ProjectPickerBottomSheet.show(context, c.id, (projectId) {
                                context.push('/pending-payments/add?type=receivable&linkedProjectId=$projectId&linkedClientId=${c.id}');
                              });
                            }),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // Summary Cards
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Financial Overview', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(child: _buildSummaryCard(context, 'Total Received', details.totalReceived, colors.primary)),
                          const SizedBox(width: 12),
                          Expanded(child: _buildSummaryCard(context, 'Pending Amount', details.totalPending, Colors.orange)),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(child: _buildSummaryCard(context, 'Profit / Net', details.profit, details.profit >= 0 ? colors.income : colors.expense)),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Container(
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: colors.surface,
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(color: colors.border),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('Total Projects', style: TextStyle(color: colors.textSecondary, fontSize: 12)),
                                  const SizedBox(height: 8),
                                  Text('${details.projects.length}', style: TextStyle(color: colors.textPrimary, fontSize: 20, fontWeight: FontWeight.bold)),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),

              // Contact & Notes
              if ((c.email != null && c.email!.isNotEmpty) || (c.phone != null && c.phone!.isNotEmpty) || (c.note != null && c.note!.isNotEmpty))
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: colors.surface,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: colors.border),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Contact & Notes', style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold, color: colors.textSecondary)),
                          const SizedBox(height: 12),
                          if (c.email != null && c.email!.isNotEmpty)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 8),
                              child: Row(
                                children: [
                                  Icon(FluentIcons.mail_24_regular, color: colors.textSecondary, size: 16),
                                  const SizedBox(width: 8),
                                  Text(c.email!, style: TextStyle(color: colors.textPrimary)),
                                ],
                              ),
                            ),
                          if (c.phone != null && c.phone!.isNotEmpty)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 8),
                              child: Row(
                                children: [
                                  Icon(FluentIcons.phone_24_regular, color: colors.textSecondary, size: 16),
                                  const SizedBox(width: 8),
                                  Text(c.phone!, style: TextStyle(color: colors.textPrimary)),
                                ],
                              ),
                            ),
                          if (c.note != null && c.note!.isNotEmpty)
                            Padding(
                              padding: const EdgeInsets.only(top: 8),
                              child: Text(c.note!, style: TextStyle(color: colors.textSecondary)),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),

              // Linked Memory Notes
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: LinkedNotesWidget(
                    linkedClientId: clientId,
                    prefilledType: 'client',
                  ),
                ),
              ),

              // Linked Follow-ups
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: LinkedFollowupsWidget(
                    linkedClientId: clientId,
                  ),
                ),
              ),

              // Projects
              if (details.projects.isNotEmpty)
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text('Projects', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
                            TextButton(
                              onPressed: () => context.push('/projects?clientId=$clientId'),
                              child: const Text('View All'),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        ...details.projects.map((p) => Card(
                          color: colors.surface,
                          margin: const EdgeInsets.only(bottom: 8),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), side: BorderSide(color: colors.border)),
                          elevation: 0,
                          child: ListTile(
                            title: Text(p.title, style: const TextStyle(fontWeight: FontWeight.bold)),
                            subtitle: Text(p.status.toUpperCase(), style: TextStyle(color: colors.primary, fontSize: 12)),
                            trailing: const Icon(FluentIcons.chevron_right_24_regular),
                            onTap: () => context.push('/projects/${p.id}'),
                          ),
                        )),
                      ],
                    ),
                  ),
                ),

              // Pending Receivables
              if (details.pendingPayments.isNotEmpty)
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Pending Receivables', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
                        const SizedBox(height: 12),
                        ...details.pendingPayments.map((pp) => Card(
                          color: colors.surface,
                          margin: const EdgeInsets.only(bottom: 8),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), side: BorderSide(color: colors.border)),
                          elevation: 0,
                          child: ListTile(
                            title: Text(pp.note ?? pp.personOrClient, style: const TextStyle(fontWeight: FontWeight.bold)),
                            subtitle: Text('Due: ${DateFormat.yMMMd().format(pp.dueDate)}'),
                            trailing: Text(CurrencyFormatter.format(pp.remainingAmount ?? pp.amount), style: const TextStyle(color: Colors.orange, fontWeight: FontWeight.bold, fontSize: 16)),
                            onTap: () => context.push('/pending-payments/${pp.id}'),
                          ),
                        )),
                      ],
                    ),
                  ),
                ),

              // Recent Transactions
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Recent Transactions', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
                      TextButton(
                        onPressed: () => context.push('/transactions?linkedClientId=$clientId'),
                        child: const Text('View All'),
                      )
                    ],
                  ),
                ),
              ),
              if (details.transactions.isEmpty)
                SliverToBoxAdapter(
                  child: Center(
                    child: Padding(
                      padding: const EdgeInsets.all(32),
                      child: Text('No transactions found.', style: TextStyle(color: colors.textSecondary)),
                    ),
                  ),
                )
              else
                SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      final txList = List.of(details.transactions)..sort((a, b) => b.date.compareTo(a.date));
                      if (index >= txList.length || index >= 5) return null; // Show only top 5 recent
                      final tx = txList[index];
                      final isIncome = tx.type == 'income';
                      return ListTile(
                        leading: CircleAvatar(
                          backgroundColor: isIncome ? colors.income.withValues(alpha: 0.1) : colors.expense.withValues(alpha: 0.1),
                          child: Icon(isIncome ? FluentIcons.arrow_down_24_regular : FluentIcons.arrow_up_24_regular, color: isIncome ? colors.income : colors.expense),
                        ),
                        title: Text(tx.title ?? 'Transaction', style: const TextStyle(fontWeight: FontWeight.bold)),
                        subtitle: Text(DateFormat.yMMMd().format(tx.date)),
                        trailing: Text(
                          '${isIncome ? "+" : "-"}${CurrencyFormatter.format(tx.amount)}',
                          style: TextStyle(color: isIncome ? colors.income : colors.expense, fontWeight: FontWeight.bold),
                        ),
                        onTap: () => context.push('/transactions/${tx.id}'),
                      );
                    },
                    childCount: details.transactions.length > 5 ? 5 : details.transactions.length,
                  ),
                ),
              
              const SliverToBoxAdapter(child: SizedBox(height: 32)),
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(child: Text('Error: $err', style: TextStyle(color: colors.expense))),
      ),
    );
  }

  Widget _buildStatusBadge(BuildContext context, String status) {
    final colors = context.appColors;
    Color bg = colors.surface;
    Color fg = colors.textSecondary;
    
    if (status == 'active') {
      bg = colors.primary.withValues(alpha: 0.1);
      fg = colors.primary;
    } else if (status == 'archived') {
      bg = colors.expense.withValues(alpha: 0.1);
      fg = colors.expense;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(12)),
      child: Text(
        status.toUpperCase(),
        style: TextStyle(color: fg, fontSize: 12, fontWeight: FontWeight.bold),
      ),
    );
  }

  Widget _buildSummaryCard(BuildContext context, String title, double amount, Color amountColor) {
    final colors = context.appColors;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: colors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: TextStyle(color: colors.textSecondary, fontSize: 12)),
          const SizedBox(height: 8),
          Text(CurrencyFormatter.format(amount), style: TextStyle(color: amountColor, fontSize: 20, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  Widget _buildActionButton(BuildContext context, String label, IconData icon, VoidCallback onTap) {
    final colors = context.appColors;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: colors.primary.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 20, color: colors.primary),
            const SizedBox(width: 8),
            Text(label, style: TextStyle(color: colors.primary, fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }

  void _confirmDelete(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Client?'),
        content: const Text('Are you sure you want to delete this client? Linked projects and transactions will not be deleted but will lose their client reference.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          TextButton(
            onPressed: () async {
              Navigator.pop(ctx);
              await ref.read(clientRepositoryProvider).deleteClient(clientId);
              ref.invalidate(clientsProvider);
              ref.invalidate(businessAnalyticsProvider);
              if (context.mounted) {
                context.pop();
              }
            },
            child: Text('Delete', style: TextStyle(color: context.appColors.expense)),
          ),
        ],
      ),
    );
  }
}
