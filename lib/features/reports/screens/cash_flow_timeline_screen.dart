import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fluentui_system_icons/fluentui_system_icons.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_colors_extension.dart';
import '../../../core/widgets/app_ui.dart';
import '../../../core/widgets/transaction_card.dart';
import '../providers/cash_flow_timeline_provider.dart';
import '../../../core/widgets/money_text.dart';

class CashFlowTimelineScreen extends ConsumerWidget {
  const CashFlowTimelineScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.appColors;
    final timelineGroupsAsync = ref.watch(cashFlowTimelineProvider);
    return Scaffold(
      backgroundColor: colors.background,
      appBar: AppBar(
        title: const Text('Cash flow'),
        backgroundColor: colors.background,
      ),
      body: timelineGroupsAsync.when(
        skipLoadingOnReload: true,
        loading: () => const Padding(padding: EdgeInsets.all(20), child: SkeletonList(rows: 6)),
        error: (err, _) => Center(child: Text('Error: $err', style: TextStyle(color: colors.expense))),
        data: (timelineGroups) {
          if (timelineGroups.isEmpty) {
            return const Center(
              child: AppEmptyState(
                icon: FluentIcons.clock_24_regular,
                title: 'No cash flow yet',
                message: 'Money in and out shows here as you record it.',
              ),
            );
          }
          return ListView.builder(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
              itemCount: timelineGroups.length,
              itemBuilder: (context, index) {
                final group = timelineGroups[index];
                
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(4, 8, 4, 8),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            group.title,
                            style: TextStyle(color: colors.textSecondary, fontSize: 13, fontWeight: FontWeight.w700),
                          ),
                          Row(
                            children: [
                              if (group.incomeTotal > 0)
                                MoneyText(group.incomeTotal, sign: '+', style: TextStyle(color: colors.income, fontSize: 12, fontWeight: FontWeight.w800)),
                              if (group.incomeTotal > 0 && group.expenseTotal > 0)
                                Text('  |  ', style: TextStyle(color: colors.textSecondary, fontSize: 12)),
                              if (group.expenseTotal > 0)
                                MoneyText(group.expenseTotal, sign: '-', style: TextStyle(color: colors.expense, fontSize: 12, fontWeight: FontWeight.w800)),
                            ],
                          ),
                        ],
                      ),
                    ),
                    AppListGroup(
                      children: [
                        for (final t in group.transactions)
                          TransactionCard(
                            data: t,
                            grouped: true,
                            onTap: () => context.push('/transactions/${t.id}'),
                          ),
                      ],
                    ),
                    const SizedBox(height: 14),
                  ],
                );
              },
            );
        },
      ),
    );
  }
}
