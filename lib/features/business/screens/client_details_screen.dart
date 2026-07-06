import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../core/theme/app_colors_extension.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../core/widgets/amount_text.dart';
import '../providers/client_details_provider.dart';
import '../providers/clients_provider.dart';
import '../../../data/repositories/providers.dart';

class ClientDetailsScreen extends ConsumerWidget {
  final String clientId;
  const ClientDetailsScreen({super.key, required this.clientId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final detailsAsync = ref.watch(clientDetailsProvider(clientId));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Client Details', style: TextStyle(fontWeight: FontWeight.w600)),
        actions: [
          IconButton(icon: const Icon(Icons.edit), onPressed: () => context.push('/clients/edit/$clientId')),
          IconButton(
            icon: const Icon(Icons.delete_outline), 
            color: context.appColors.expense,
            onPressed: () => _confirmDelete(context, ref),
          ),
        ],
      ),
      body: detailsAsync.when(
        data: (details) {
          if (details == null) return const Center(child: Text('Client not found'));
          final c = details.client;
          return CustomScrollView(
            slivers: [
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: context.appColors.primary.withValues(alpha: 0.1),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(Icons.business, color: context.appColors.primary, size: 48),
                      ),
                      const SizedBox(height: 16),
                      Text(c.name, style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold)),
                      if (c.companyName != null) Text(c.companyName!, style: TextStyle(color: context.appColors.textSecondary)),
                      const SizedBox(height: 24),
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: context.appColors.surface,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: context.appColors.border),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('LIFETIME VALUE (LTV)', style: TextStyle(color: context.appColors.textSecondary, fontSize: 12, fontWeight: FontWeight.bold, letterSpacing: 1.2)),
                            const SizedBox(height: 8),
                            AmountText(amount: details.ltv, style: TextStyle(color: context.appColors.textPrimary, fontWeight: FontWeight.bold, fontSize: 28)),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: _buildStatCard(context, 'Total Received', details.totalPaid, context.appColors.income),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: _buildStatCard(context, 'Pending', details.totalPending, Colors.orange),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: _buildStatCard(context, 'Overdue', details.overdueAmount, context.appColors.expense),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: _buildStatCard(context, 'Avg Project Value', details.averageProjectValue, context.appColors.textPrimary),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      if (details.lastPaymentDate != null)
                        Text('Last Payment: ${DateFormat.yMMMd().format(details.lastPaymentDate!)}', style: TextStyle(color: context.appColors.textSecondary, fontSize: 13)),
                    ],
                  ),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                sliver: SliverToBoxAdapter(
                  child: Text('Projects', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.all(16),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      final p = details.projects[index];
                      return Card(
                        color: context.appColors.surface,
                        margin: const EdgeInsets.only(bottom: 8),
                        child: ListTile(
                          title: Text(p.title),
                          subtitle: Text(p.status),
                          trailing: Text(CurrencyFormatter.format(p.budgetAmount), style: const TextStyle(fontWeight: FontWeight.bold)),
                          onTap: () => context.push('/projects/${p.id}'),
                        ),
                      );
                    },
                    childCount: details.projects.length,
                  ),
                ),
              )
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(child: Text('Error: $err')),
      ),
    );
  }

  Widget _buildStatCard(BuildContext context, String title, double amount, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: context.appColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: context.appColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: TextStyle(color: context.appColors.textSecondary, fontSize: 13)),
          const SizedBox(height: 8),
          AmountText(amount: amount, style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 18)),
        ],
      ),
    );
  }

  Future<void> _confirmDelete(BuildContext context, WidgetRef ref) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Archive Client'),
        content: const Text('Are you sure you want to archive this client? Its financial history will be preserved.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: FilledButton.styleFrom(backgroundColor: context.appColors.expense),
            child: const Text('Archive'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await ref.read(clientRepositoryProvider).deleteClient(clientId);
      ref.invalidate(clientsProvider);
      if (context.mounted) {
        context.pop();
      }
    }
  }
}
