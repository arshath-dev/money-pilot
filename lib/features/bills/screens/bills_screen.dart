import 'package:flutter/material.dart';
import '../../../core/widgets/app_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:finance_manager/core/theme/app_colors_extension.dart';
import '../../../core/utils/date_formatter.dart';
import '../providers/bills_provider.dart';
import '../../../core/widgets/money_text.dart';

class BillsScreen extends ConsumerWidget {
  const BillsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final billsAsync = ref.watch(billsProvider);

    return Scaffold(
      backgroundColor: context.appColors.background,
      appBar: AppBar(
        title: Text('Bills', style: TextStyle(color: context.appColors.textPrimary, fontWeight: FontWeight.bold)),
        backgroundColor: context.appColors.surface,
        actions: [
          IconButton(
            icon: Icon(Icons.add, color: context.appColors.primary),
            onPressed: () => context.push('/bills/add'),
          ),
        ],
      ),
      body: billsAsync.when(
        skipLoadingOnReload: true,
        data: (bills) {
          if (bills.isEmpty) {
            return Center(
              child: Text(
                'No bills found. Add one to get started!',
                style: TextStyle(color: context.appColors.textSecondary),
              ),
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: bills.length,
            separatorBuilder: (context, index) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final bill = bills[index];
              final isOverdue = bill.displayStatus == 'overdue';
              
              return InkWell(
                onTap: () => context.push('/bills/${bill.id}'),
                borderRadius: BorderRadius.circular(16),
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: context.appColors.surface,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: isOverdue ? context.appColors.expense.withValues(alpha: 0.3) : context.appColors.border),
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: context.appColors.primary.withValues(alpha: 0.1),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(Icons.receipt_long, color: context.appColors.primary),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(bill.name, style: TextStyle(color: context.appColors.textPrimary, fontWeight: FontWeight.bold, fontSize: 16)),
                            const SizedBox(height: 4),
                            Text(
                              'Due: ${DateFormatter.formatTransactionDate(bill.dueDate)} • ${bill.frequency.toUpperCase()}',
                              style: TextStyle(color: isOverdue ? context.appColors.expense : context.appColors.textSecondary, fontSize: 12),
                            ),
                          ],
                        ),
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          MoneyText(bill.amount,
                            style: TextStyle(color: context.appColors.textPrimary, fontWeight: FontWeight.bold, fontSize: 16),
                          ),
                          const SizedBox(height: 4),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                            decoration: BoxDecoration(
                              color: bill.displayStatus == 'paid' 
                                  ? context.appColors.income.withValues(alpha: 0.1) 
                                  : isOverdue ? context.appColors.expense.withValues(alpha: 0.1) : context.appColors.primary.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              bill.displayStatus.toUpperCase(),
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                                color: bill.displayStatus == 'paid' 
                                    ? context.appColors.income 
                                    : isOverdue ? context.appColors.expense : context.appColors.primary,
                              ),
                            ),
                          ),
                        ],
                      ),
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
