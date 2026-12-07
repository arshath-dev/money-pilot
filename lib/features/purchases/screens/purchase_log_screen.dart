import 'package:flutter/material.dart';
import '../../../core/widgets/app_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:finance_manager/core/theme/app_colors_extension.dart';
import '../../../features/transactions/providers/transactions_provider.dart';
import '../../../core/utils/date_formatter.dart';
import '../../../core/widgets/money_text.dart';

class PurchaseLogScreen extends ConsumerWidget {
  const PurchaseLogScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final transactionsAsync = ref.watch(transactionsProvider);

    return Scaffold(
      backgroundColor: context.appColors.background,
      appBar: AppBar(
        title: Text('Purchase Log', style: TextStyle(color: context.appColors.textPrimary, fontWeight: FontWeight.bold)),
        backgroundColor: context.appColors.background,
        elevation: 0,
        iconTheme: IconThemeData(color: context.appColors.textPrimary),
      ),
      body: transactionsAsync.when(
        skipLoadingOnReload: true,
        data: (transactions) {
          final purchases = transactions.where((t) => t.purchaseItemName != null && t.purchaseItemName!.isNotEmpty).toList()
            ..sort((a, b) => b.date.compareTo(a.date));

          if (purchases.isEmpty) {
            return Center(
              child: Text(
                'No purchases logged yet.',
                style: TextStyle(color: context.appColors.textSecondary),
              ),
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: purchases.length,
            separatorBuilder: (context, index) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final t = purchases[index];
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
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            t.purchaseItemName!,
                            style: TextStyle(color: context.appColors.textPrimary, fontSize: 16, fontWeight: FontWeight.w600),
                          ),
                        ),
                        MoneyText(t.amount,
                          style: TextStyle(color: context.appColors.textPrimary, fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          t.shop ?? 'Unknown Shop',
                          style: TextStyle(color: context.appColors.textSecondary, fontSize: 14),
                        ),
                        Text(
                          DateFormatter.formatTransactionDate(t.date),
                          style: TextStyle(color: context.appColors.textSecondary, fontSize: 14),
                        ),
                      ],
                    ),
                    if (t.needWantType != null || t.satisfaction != null) ...[
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          if (t.needWantType != null)
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                color: context.appColors.primary.withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                t.needWantType!.toUpperCase(),
                                style: TextStyle(color: context.appColors.primary, fontSize: 12, fontWeight: FontWeight.bold),
                              ),
                            ),
                          const SizedBox(width: 8),
                          if (t.satisfaction != null)
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                color: Colors.amber.withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                'Satisfaction: ${t.satisfaction}/5',
                                style: TextStyle(color: Colors.amber[800], fontSize: 12, fontWeight: FontWeight.bold),
                              ),
                            ),
                        ],
                      ),
                    ]
                  ],
                ),
              );
            },
          );
        },
        loading: () => const Padding(padding: EdgeInsets.all(20), child: SkeletonList(rows: 4)),
        error: (err, _) => const Center(child: Text('Error loading purchases')),
      ),
    );
  }
}
