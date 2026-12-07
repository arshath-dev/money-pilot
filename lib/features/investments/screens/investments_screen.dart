import 'package:flutter/material.dart';
import '../../../core/widgets/app_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:finance_manager/core/theme/app_colors_extension.dart';
import '../providers/investments_provider.dart';
import '../../../core/widgets/money_text.dart';

class InvestmentsScreen extends ConsumerWidget {
  const InvestmentsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final investmentsAsync = ref.watch(investmentsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Investments', style: TextStyle(fontWeight: FontWeight.w600)),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => context.push('/investments/add'),
          ),
        ],
      ),
      body: investmentsAsync.when(
        skipLoadingOnReload: true,
        data: (investments) {
          if (investments.isEmpty) {
            return Center(
              child: Text('No active investments found.', style: TextStyle(color: context.appColors.textSecondary)),
            );
          }
          
          final totalInvested = investments.fold<double>(0.0, (s, i) => s + i.amountInvested);
          final totalCurrent = investments.fold<double>(0.0, (s, i) => s + i.currentValue);
          final returnAmount = totalCurrent - totalInvested;
          final returnPercentage = totalInvested > 0 ? (returnAmount / totalInvested) * 100 : 0.0;
          final isPositive = returnAmount >= 0;

          return CustomScrollView(
            slivers: [
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [context.appColors.primary, context.appColors.primaryDark],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: Column(
                      children: [
                        Text(
                          'Total Investment Value',
                          style: TextStyle(color: context.appColors.textPrimary.withValues(alpha: 0.9), fontSize: 14),
                        ),
                        const SizedBox(height: 8),
                        MoneyText(totalCurrent,
                          style: TextStyle(
                            color: context.appColors.textPrimary,
                            fontSize: 32,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Invested', style: TextStyle(color: context.appColors.textPrimary.withValues(alpha: 0.7), fontSize: 12)),
                                MoneyText(totalInvested, style: TextStyle(color: context.appColors.textPrimary, fontWeight: FontWeight.bold)),
                              ],
                            ),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text('Total Returns', style: TextStyle(color: context.appColors.textPrimary.withValues(alpha: 0.7), fontSize: 12)),
                                Row(
                                  children: [
                                    Icon(isPositive ? Icons.arrow_upward : Icons.arrow_downward, color: isPositive ? context.appColors.income : context.appColors.expense, size: 14),
                                    Text.rich(
                                      TextSpan(children: [
                                        MoneyText.span(context, returnAmount.abs(),
                                            style: TextStyle(color: isPositive ? context.appColors.income : context.appColors.expense, fontWeight: FontWeight.bold)),
                                        TextSpan(text: ' (${returnPercentage.toStringAsFixed(1)}%)'),
                                      ]),
                                      style: TextStyle(color: isPositive ? context.appColors.income : context.appColors.expense, fontWeight: FontWeight.bold),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      final inv = investments[index];
                      final diff = inv.currentValue - inv.amountInvested;
                      final isUp = diff >= 0;
                      
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: GestureDetector(
                          onTap: () => context.push('/investments/${inv.id}'),
                          child: Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: context.appColors.surface,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(color: context.appColors.border),
                            ),
                            child: Row(
                              children: [
                                Container(
                                  width: 48,
                                  height: 48,
                                  decoration: BoxDecoration(
                                    color: context.appColors.primary.withValues(alpha: 0.1),
                                    shape: BoxShape.circle,
                                  ),
                                  child: Icon(Icons.show_chart, color: context.appColors.primary),
                                ),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(inv.name, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
                                      Text(inv.type.toUpperCase(), style: TextStyle(color: context.appColors.textSecondary, fontSize: 12)),
                                    ],
                                  ),
                                ),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    MoneyText(inv.currentValue,
                                      style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                                    ),
                                    MoneyText(diff.abs(), sign: isUp ? '+' : '-',
                                      style: TextStyle(color: isUp ? context.appColors.income : context.appColors.expense, fontSize: 12, fontWeight: FontWeight.bold),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                    childCount: investments.length,
                  ),
                ),
              ),
              const SliverToBoxAdapter(child: SizedBox(height: 32)),
            ],
          );
        },
        loading: () => const Padding(padding: EdgeInsets.all(20), child: SkeletonList(rows: 4)),
        error: (err, _) => const Center(child: Text('Error loading investments')),
      ),
    );
  }
}
