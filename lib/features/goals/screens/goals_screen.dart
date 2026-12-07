import 'package:flutter/material.dart';
import '../../../core/widgets/app_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:finance_manager/core/theme/app_colors_extension.dart';
import '../../../core/utils/currency_formatter.dart';
import '../providers/goals_provider.dart';
import '../../../core/widgets/money_text.dart';

class GoalsScreen extends ConsumerWidget {
  const GoalsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final goalsAsync = ref.watch(goalsProvider);

    return Scaffold(
      backgroundColor: context.appColors.background,
      appBar: AppBar(
        title: Text('Goals', style: TextStyle(color: context.appColors.textPrimary, fontWeight: FontWeight.bold)),
        backgroundColor: context.appColors.surface,
        actions: [
          IconButton(
            icon: Icon(Icons.add, color: context.appColors.primary),
            onPressed: () => context.push('/goals/add'),
          ),
        ],
      ),
      body: goalsAsync.when(
        skipLoadingOnReload: true,
        data: (goals) {
          if (goals.isEmpty) {
            return Center(
              child: Text(
                'No goals found. Set a goal to save for your future!',
                style: TextStyle(color: context.appColors.textSecondary),
              ),
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: goals.length,
            separatorBuilder: (context, index) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final goal = goals[index];
              final progress = goal.targetAmount > 0 
                  ? (goal.currentAmount / goal.targetAmount).clamp(0.0, 1.0) 
                  : 0.0;
              
              final isCompleted = goal.status == 'completed' || progress >= 1.0;
              final color = isCompleted ? context.appColors.income : context.appColors.primary;

              return InkWell(
                onTap: () => context.push('/goals/${goal.id}'),
                borderRadius: BorderRadius.circular(16),
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: context.appColors.surface,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: context.appColors.border),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              Icon(isCompleted ? Icons.check_circle : Icons.track_changes, color: color),
                              const SizedBox(width: 8),
                              Text(goal.name, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600, color: context.appColors.textPrimary)),
                            ],
                          ),
                          MoneyText(goal.currentAmount,
                            style: TextStyle(fontWeight: FontWeight.bold, color: color),
                          ),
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
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('${(progress * 100).toStringAsFixed(1)}%', style: TextStyle(color: context.appColors.textSecondary, fontSize: 12)),
                          Text('Target: ${CurrencyFormatter.format(goal.targetAmount)}', style: TextStyle(color: context.appColors.textSecondary, fontSize: 12)),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text('By ${DateFormat.yMMMd().format(goal.targetDate)}', style: TextStyle(color: context.appColors.textSecondary, fontSize: 12)),
                    ],
                  ),
                ),
              );
            },
          );
        },
        loading: () => const Padding(padding: EdgeInsets.all(20), child: SkeletonList(rows: 4)),
        error: (err, _) => Center(child: Text('Error: $err')),
      ),
    );
  }
}
