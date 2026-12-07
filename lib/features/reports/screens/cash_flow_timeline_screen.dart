import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fluentui_system_icons/fluentui_system_icons.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_colors_extension.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../core/widgets/transaction_card.dart';
import '../providers/cash_flow_timeline_provider.dart';

class CashFlowTimelineScreen extends ConsumerWidget {
  const CashFlowTimelineScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.appColors;
    final timelineGroupsAsync = ref.watch(cashFlowTimelineProvider);
    return Scaffold(
      backgroundColor: colors.background,
      appBar: AppBar(
        title: Text('Cash Flow Timeline', style: TextStyle(color: colors.textPrimary, fontWeight: FontWeight.bold)),
        backgroundColor: colors.background,
        elevation: 0,
        centerTitle: true,
      ),
      body: timelineGroupsAsync.when(
        skipLoadingOnReload: true,
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(child: Text('Error: $err', style: TextStyle(color: colors.expense))),
        data: (timelineGroups) {
          if (timelineGroups.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(FluentIcons.clock_24_regular, size: 64, color: colors.textSecondary.withValues(alpha: 0.3)),
                  const SizedBox(height: 16),
                  Text('No cash flow history yet.', style: TextStyle(color: colors.textSecondary)),
                ],
              ),
            );
          }
          return ListView.builder(
              padding: const EdgeInsets.symmetric(vertical: 16),
              itemCount: timelineGroups.length,
              itemBuilder: (context, index) {
                final group = timelineGroups[index];
                
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            group.title.toUpperCase(),
                            style: TextStyle(color: colors.textSecondary, fontSize: 12, fontWeight: FontWeight.bold, letterSpacing: 1),
                          ),
                          Row(
                            children: [
                              if (group.incomeTotal > 0)
                                Text('+${CurrencyFormatter.format(group.incomeTotal)}', style: const TextStyle(color: Colors.green, fontSize: 12, fontWeight: FontWeight.bold)),
                              if (group.incomeTotal > 0 && group.expenseTotal > 0)
                                Text('  |  ', style: TextStyle(color: colors.textSecondary, fontSize: 12)),
                              if (group.expenseTotal > 0)
                                Text('-${CurrencyFormatter.format(group.expenseTotal)}', style: const TextStyle(color: Colors.red, fontSize: 12, fontWeight: FontWeight.bold)),
                            ],
                          ),
                        ],
                      ),
                    ),
                    ...group.transactions.map((t) => TransactionCard(
                      data: t,
                      onTap: () => context.push('/transactions/${t.id}'),
                    )),
                    const SizedBox(height: 16),
                  ],
                );
              },
            );
        },
      ),
    );
  }
}
