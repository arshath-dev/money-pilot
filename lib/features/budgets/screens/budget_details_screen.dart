import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:finance_manager/core/theme/app_colors_extension.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../data/models/budget_model.dart';
import '../../../data/models/transaction_model.dart';
import '../../../data/repositories/providers.dart';
import '../providers/budget_details_provider.dart';
import '../../../core/widgets/transaction_card.dart';
import '../../transactions/providers/transactions_display_provider.dart';

class BudgetDetailsScreen extends ConsumerWidget {
  final String budgetId;

  const BudgetDetailsScreen({
    super.key,
    required this.budgetId,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stateAsync = ref.watch(budgetDetailsProvider(budgetId));

    return Scaffold(
      backgroundColor: context.appColors.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text('Budget Details', style: TextStyle(color: context.appColors.textPrimary)),
        iconTheme: IconThemeData(color: context.appColors.textPrimary),
        actions: [
          stateAsync.whenOrNull(
            data: (state) => IconButton(
              icon: Icon(
                state.budget.deletedAt != null ? Icons.restore : Icons.edit,
                color: context.appColors.primary,
              ),
              onPressed: () {
                if (state.budget.deletedAt != null) {
                  _confirmRestore(context, ref, state.budget);
                  return;
                }
                _showEditDialog(context, state.budget);
              },
            ),
          ) ?? const SizedBox.shrink(),
          stateAsync.whenOrNull(
            data: (state) {
              if (state.budget.deletedAt != null) {
                return const SizedBox.shrink(); // Hide delete button if already archived
              }
              return IconButton(
                icon: Icon(Icons.delete_outline, color: context.appColors.expense),
                onPressed: () {
                  _confirmDelete(context, ref, state.budget, state.matchingTransactions.isNotEmpty);
                },
              );
            },
          ) ?? const SizedBox.shrink(),
        ],
      ),
      body: stateAsync.when(
        loading: () => Center(child: CircularProgressIndicator(color: context.appColors.primary)),
        error: (error, stack) => Center(
          child: Text('Error: $error', style: TextStyle(color: context.appColors.expense)),
        ),
        data: (state) => _buildContent(context, state, ref),
      ),
    );
  }

  Widget _buildContent(BuildContext context, BudgetDetailsState state, WidgetRef ref) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeader(context, state.budget),
          const SizedBox(height: 32),
          _buildMetricsGrid(context, state.budget, state.totalSpent),
          const SizedBox(height: 32),
          if (state.matchingTransactions.isNotEmpty) ...[
            const SizedBox(height: 32),
            _buildTransactionsList(context, ref, state.matchingTransactions),
          ] else ...[
            Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Text(
                  'No transactions found for this budget yet.',
                  style: TextStyle(color: context.appColors.textSecondary),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context, BudgetModel budget) {
    final monthName = DateFormat('MMMM yyyy').format(DateTime(budget.year, budget.month));
    String title = 'General Budget';
    if (budget.categoryId != null) {
      title = 'Category Budget';
    } else if (budget.lifeArea != null) {
      title = 'Life Area Budget';
    }

    return Center(
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: context.appColors.surface,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: context.appColors.primary.withValues(alpha: 0.2),
                  blurRadius: 20,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: Icon(
              Icons.pie_chart,
              size: 48,
              color: context.appColors.primary,
            ),
          ),
          const SizedBox(height: 24),
          Text(
            title,
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: context.appColors.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          if (budget.deletedAt != null)
            Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(
                color: context.appColors.expense.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Text(
                'ARCHIVED',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: context.appColors.expense,
                ),
              ),
            ),
          Text(
            monthName.toUpperCase(),
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: context.appColors.textSecondary,
              letterSpacing: 1.2,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMetricsGrid(BuildContext context, BudgetModel budget, double totalSpent) {
    final remaining = budget.limitAmount - totalSpent;
    final progress = budget.limitAmount > 0 
        ? (totalSpent / budget.limitAmount).clamp(0.0, 1.0) 
        : 0.0;
    
    final isOverBudget = totalSpent > budget.limitAmount;
    final progressColor = isOverBudget ? context.appColors.expense : context.appColors.primary;

    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _buildMetricCard(
                context,
                'Budget Limit',
                CurrencyFormatter.format(budget.limitAmount),
                context.appColors.textPrimary,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: _buildMetricCard(
                context,
                'Total Spent',
                CurrencyFormatter.format(totalSpent),
                isOverBudget ? context.appColors.expense : context.appColors.primary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: context.appColors.surface,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: context.appColors.textPrimary.withValues(alpha: 0.05),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Budget Usage',
                    style: TextStyle(color: context.appColors.textSecondary, fontSize: 14),
                  ),
                  Text(
                    '${(progress * 100).toStringAsFixed(0)}%',
                    style: TextStyle(color: progressColor, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              LinearProgressIndicator(
                value: progress,
                backgroundColor: context.appColors.border,
                valueColor: AlwaysStoppedAnimation<Color>(progressColor),
                minHeight: 8,
                borderRadius: BorderRadius.circular(4),
              ),
              const SizedBox(height: 12),
              Text(
                isOverBudget
                    ? '${CurrencyFormatter.format(totalSpent - budget.limitAmount)} over budget'
                    : '${CurrencyFormatter.format(remaining)} remaining',
                style: TextStyle(color: context.appColors.textSecondary, fontSize: 13),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildMetricCard(BuildContext context, String title, String value, Color color) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: context.appColors.surface,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: context.appColors.textPrimary.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              color: context.appColors.textSecondary,
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              color: color,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget _buildTransactionsList(BuildContext context, WidgetRef ref, List<TransactionModel> transactions) {
    final displayDataAsync = ref.watch(transactionsDisplayProvider(transactions));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Matching Transactions',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: context.appColors.textPrimary,
          ),
        ),
        const SizedBox(height: 16),
        displayDataAsync.when(
          data: (displayData) => ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: displayData.length,
            separatorBuilder: (context, index) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final data = displayData[index];
              return TransactionCard(
                data: data,
                onTap: () {
                  context.push('/transactions/${data.id}');
                },
              );
            },
          ),
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (err, _) => const Center(child: Text('Error loading transactions')),
        ),
      ],
    );
  }

  void _showEditDialog(BuildContext context, BudgetModel budget) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
        ),
        child: const Text('Add/Edit Budget not available'),
      ),
    );
  }

  void _confirmRestore(BuildContext context, WidgetRef ref, BudgetModel budget) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: context.appColors.surface,
        title: const Text('Restore Budget?'),
        content: Text(
          'This will unarchive the budget and make it visible again.',
          style: TextStyle(color: context.appColors.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => context.pop(),
            child: Text('Cancel', style: TextStyle(color: context.appColors.textSecondary)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: context.appColors.primary,
            ),
            onPressed: () async {
              final repo = ref.read(budgetRepositoryProvider);
              await repo.updateBudget(budget.copyWith(
                clearDeletedAt: true,
                updatedAt: DateTime.now(),
              ));
              if (context.mounted) {
                context.pop();
              }
            },
            child: Text('Restore', style: TextStyle(color: context.appColors.textPrimary)),
          ),
        ],
      ),
    );
  }

  void _confirmDelete(BuildContext context, WidgetRef ref, BudgetModel budget, bool hasTransactions) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: context.appColors.surface,
        title: Text(hasTransactions ? 'Archive Budget?' : 'Delete Budget?'),
        content: Text(
          hasTransactions
              ? 'This budget has matching transactions in its month. To preserve historical budget reports, it will be archived instead of permanently deleted.'
              : 'Are you sure you want to permanently delete this budget?',
          style: TextStyle(color: context.appColors.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => context.pop(),
            child: Text('Cancel', style: TextStyle(color: context.appColors.textSecondary)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: context.appColors.expense,
            ),
            onPressed: () async {
              final repo = ref.read(budgetRepositoryProvider);
              if (hasTransactions) {
                // Archive
                await repo.updateBudget(budget.copyWith(
                  deletedAt: DateTime.now(),
                  updatedAt: DateTime.now(),
                ));
              } else {
                // Delete
                await repo.deleteBudget(budget.id);
              }
              
              if (context.mounted) {
                context.pop(); // close dialog
                context.pop(); // go back
              }
            },
            child: Text(hasTransactions ? 'Archive' : 'Delete', style: TextStyle(color: context.appColors.textPrimary)),
          ),
        ],
      ),
    );
  }
}
