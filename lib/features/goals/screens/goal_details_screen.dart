import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:finance_manager/core/theme/app_colors_extension.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../data/models/goal_model.dart';
import '../../../data/repositories/providers.dart';
import '../providers/goal_details_provider.dart';
import '../providers/goals_provider.dart';
import '../../../core/widgets/transaction_card.dart';
import '../../transactions/providers/transactions_display_provider.dart';

class GoalDetailsScreen extends ConsumerWidget {
  final String goalId;

  const GoalDetailsScreen({
    super.key,
    required this.goalId,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stateAsync = ref.watch(goalDetailsProvider(goalId));

    return Scaffold(
      backgroundColor: context.appColors.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text('Goal Details', style: TextStyle(color: context.appColors.textPrimary)),
        iconTheme: IconThemeData(color: context.appColors.textPrimary),
        actions: [
          stateAsync.whenOrNull(
            data: (state) => Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  icon: Icon(Icons.edit_outlined, color: context.appColors.primary),
                  onPressed: () {
                    context.push('/goals/edit/${state.goal.id}');
                  },
                ),
                IconButton(
                  icon: Icon(Icons.delete_outline, color: context.appColors.expense),
                  onPressed: () {
                    _confirmDelete(context, ref, state.goal);
                  },
                ),
              ],
            ),
          ) ?? const SizedBox.shrink(),
        ],
      ),
      body: stateAsync.when(
        skipLoadingOnReload: true,
        loading: () => Center(child: CircularProgressIndicator(color: context.appColors.primary)),
        error: (error, stack) => Center(
          child: Text('Error: $error', style: TextStyle(color: context.appColors.expense)),
        ),
        data: (state) => _buildContent(context, state, ref),
      ),
    );
  }

  Widget _buildContent(BuildContext context, GoalDetailsState state, WidgetRef ref) {
    final progress = state.goal.targetAmount > 0 
        ? (state.goal.currentAmount / state.goal.targetAmount).clamp(0.0, 1.0) 
        : 0.0;
    final isCompleted = state.goal.status == 'completed' || progress >= 1.0;
    final color = isCompleted ? context.appColors.income : context.appColors.primary;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: context.appColors.surface,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: color.withValues(alpha: 0.2),
                        blurRadius: 20,
                        offset: const Offset(0, 10),
                      ),
                    ],
                  ),
                  child: Icon(
                    isCompleted ? Icons.check_circle : Icons.track_changes,
                    size: 48,
                    color: color,
                  ),
                ),
                const SizedBox(height: 24),
                Text(
                  state.goal.name,
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: context.appColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  state.goal.status.replaceAll('_', ' ').toUpperCase(),
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: color,
                    letterSpacing: 1.2,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 32),
          
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: context.appColors.surface,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: context.appColors.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Progress', style: TextStyle(color: context.appColors.textSecondary)),
                    Text('${(progress * 100).toStringAsFixed(1)}%', style: TextStyle(color: color, fontWeight: FontWeight.bold)),
                  ],
                ),
                const SizedBox(height: 12),
                LinearProgressIndicator(
                  value: progress,
                  backgroundColor: context.appColors.border,
                  valueColor: AlwaysStoppedAnimation<Color>(color),
                  minHeight: 8,
                  borderRadius: BorderRadius.circular(4),
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Current', style: TextStyle(color: context.appColors.textSecondary, fontSize: 12)),
                        Text(CurrencyFormatter.format(state.goal.currentAmount), style: TextStyle(color: context.appColors.textPrimary, fontWeight: FontWeight.bold)),
                      ],
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text('Target', style: TextStyle(color: context.appColors.textSecondary, fontSize: 12)),
                        Text(CurrencyFormatter.format(state.goal.targetAmount), style: TextStyle(color: context.appColors.textPrimary, fontWeight: FontWeight.bold)),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 32),

          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: context.appColors.surface,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: context.appColors.border),
            ),
            child: Column(
              children: [
                _buildDetailRow(context, 'Target Date', DateFormat.yMMMd().format(state.goal.targetDate)),
                const Divider(height: 24),
                _buildDetailRow(context, 'Created On', DateFormat.yMMMd().format(state.goal.createdAt)),
                const Divider(height: 24),
                _buildDetailRow(context, 'Remaining', CurrencyFormatter.format((state.goal.targetAmount - state.goal.currentAmount).clamp(0.0, double.infinity))),
              ],
            ),
          ),
          const SizedBox(height: 32),

          if (state.transactions.isNotEmpty) ...[
            Text(
              'Contributions',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: context.appColors.textPrimary,
              ),
            ),
            const SizedBox(height: 16),
            ref.watch(transactionsDisplayProvider(state.transactions)).when(
              skipLoadingOnReload: true,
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
          ]
        ],
      ),
    );
  }

  Widget _buildDetailRow(BuildContext context, String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: TextStyle(color: context.appColors.textSecondary, fontSize: 14)),
        Text(value, style: TextStyle(color: context.appColors.textPrimary, fontSize: 14, fontWeight: FontWeight.w500)),
      ],
    );
  }

  void _confirmDelete(BuildContext context, WidgetRef ref, GoalModel goal) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: context.appColors.surface,
        title: const Text('Delete Goal?'),
        content: Text(
          'Are you sure you want to permanently delete this goal?',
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
              final repo = ref.read(goalRepositoryProvider);
              await repo.deleteGoal(goal.id);
              ref.invalidate(goalsProvider);
              if (context.mounted) {
                context.pop(); // close dialog
                context.pop(); // go back
              }
            },
            child: Text('Delete', style: TextStyle(color: context.appColors.textPrimary)),
          ),
        ],
      ),
    );
  }
}
