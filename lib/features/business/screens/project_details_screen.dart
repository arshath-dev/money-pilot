import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors_extension.dart';
import '../../../core/utils/currency_formatter.dart';
import '../providers/project_details_provider.dart';
import '../../../core/widgets/amount_text.dart';
import '../providers/projects_provider.dart';
import '../../../data/repositories/providers.dart';

class ProjectDetailsScreen extends ConsumerWidget {
  final String projectId;
  const ProjectDetailsScreen({super.key, required this.projectId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final detailsAsync = ref.watch(projectDetailsProvider(projectId));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Project Details', style: TextStyle(fontWeight: FontWeight.w600)),
        actions: [
          IconButton(icon: const Icon(Icons.edit), onPressed: () => context.push('/projects/edit/$projectId')),
          IconButton(
            icon: const Icon(Icons.delete_outline), 
            color: context.appColors.expense,
            onPressed: () => _confirmDelete(context, ref),
          ),
        ],
      ),
      body: detailsAsync.when(
        data: (details) {
          if (details == null) return const Center(child: Text('Project not found'));
          final p = details.project;
          
          final progress = p.budgetAmount > 0 ? (details.totalExpense / p.budgetAmount).clamp(0.0, 1.0) : 0.0;
          final isOverBudget = details.totalExpense > p.budgetAmount;

          return CustomScrollView(
            slivers: [
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(p.title, style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold)),
                      Text(p.status.toUpperCase(), style: TextStyle(color: context.appColors.textSecondary)),
                      const SizedBox(height: 24),
                      Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: context.appColors.surface,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: context.appColors.border),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Budget vs Spent', style: TextStyle(color: context.appColors.textSecondary)),
                            const SizedBox(height: 12),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(CurrencyFormatter.format(details.totalExpense), style: TextStyle(color: isOverBudget ? context.appColors.expense : context.appColors.textPrimary, fontWeight: FontWeight.bold, fontSize: 24)),
                                Text(CurrencyFormatter.format(p.budgetAmount), style: TextStyle(color: context.appColors.textSecondary)),
                              ],
                            ),
                            const SizedBox(height: 8),
                            LinearProgressIndicator(
                              value: progress,
                              backgroundColor: context.appColors.border,
                              valueColor: AlwaysStoppedAnimation<Color>(isOverBudget ? context.appColors.expense : context.appColors.primary),
                              minHeight: 8,
                              borderRadius: BorderRadius.circular(4),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: _buildStatCard(context, 'Total Income', details.totalIncome, context.appColors.income),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: _buildStatCard(context, 'Total Expense', details.totalExpense, context.appColors.expense),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: _buildStatCard(context, 'Pending', details.totalPending, Colors.orange),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: _buildProfitCard(context, 'Profit (ROI)', details.profit, details.roiPercent, context.appColors),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                sliver: SliverToBoxAdapter(
                  child: Text('Linked Transactions', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.all(16),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      final tx = details.transactions[index];
                      final isIncome = tx.type == 'income';
                      return Card(
                        color: context.appColors.surface,
                        margin: const EdgeInsets.only(bottom: 8),
                        child: ListTile(
                          title: Text(tx.title ?? 'No title'),
                          trailing: Text(
                            (isIncome ? '+' : '-') + CurrencyFormatter.format(tx.amount),
                            style: TextStyle(color: isIncome ? context.appColors.income : context.appColors.expense, fontWeight: FontWeight.bold),
                          ),
                        ),
                      );
                    },
                    childCount: details.transactions.length,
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

  Widget _buildProfitCard(BuildContext context, String title, double profit, double? roi, AppColorsExtension colors) {
    Color color = profit >= 0 ? colors.income : colors.expense;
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
          Text(title, style: TextStyle(color: colors.textSecondary, fontSize: 13)),
          const SizedBox(height: 8),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              AmountText(amount: profit, style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 18)),
              const SizedBox(width: 6),
              if (roi != null)
                Text('${roi.toStringAsFixed(1)}%', style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.w600)),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _confirmDelete(BuildContext context, WidgetRef ref) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Archive Project'),
        content: const Text('Are you sure you want to archive this project? Its financial history will be preserved.'),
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
      await ref.read(projectRepositoryProvider).deleteProject(projectId);
      ref.invalidate(projectsProvider);
      if (context.mounted) {
        context.pop();
      }
    }
  }
}
