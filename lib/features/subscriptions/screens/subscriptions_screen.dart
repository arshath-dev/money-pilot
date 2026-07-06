import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:finance_manager/core/theme/app_colors_extension.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../core/utils/date_formatter.dart';
import '../providers/subscriptions_provider.dart';

class SubscriptionsScreen extends ConsumerWidget {
  const SubscriptionsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final subscriptionsAsync = ref.watch(subscriptionsProvider);

    return Scaffold(
      backgroundColor: context.appColors.background,
      appBar: AppBar(
        title: Text('Subscriptions', style: TextStyle(color: context.appColors.textPrimary, fontWeight: FontWeight.bold)),
        backgroundColor: context.appColors.surface,
        actions: [
          IconButton(
            icon: Icon(Icons.add, color: context.appColors.primary),
            onPressed: () => context.push('/subscriptions/add'),
          ),
        ],
      ),
      body: DefaultTabController(
        length: 4,
        child: Column(
          children: [
            Container(
              color: context.appColors.surface,
              child: TabBar(
                isScrollable: true,
                labelColor: context.appColors.primary,
                unselectedLabelColor: context.appColors.textSecondary,
                indicatorColor: context.appColors.primary,
                tabs: const [
                  Tab(text: 'Active'),
                  Tab(text: 'Due Soon'),
                  Tab(text: 'Overdue'),
                  Tab(text: 'Cancelled'),
                ],
              ),
            ),
            Expanded(
              child: subscriptionsAsync.when(
                data: (subscriptions) {
                  final now = DateTime.now();
                  final today = DateTime(now.year, now.month, now.day);
                  final in7Days = today.add(const Duration(days: 7));

                  final active = subscriptions.where((s) => s.status == 'active' && s.nextRenewalDate.isAfter(today)).toList();
                  final dueSoon = subscriptions.where((s) => s.status == 'active' && s.nextRenewalDate.isAfter(today) && s.nextRenewalDate.isBefore(in7Days)).toList();
                  final overdue = subscriptions.where((s) => s.status == 'active' && s.nextRenewalDate.isBefore(today)).toList();
                  final cancelled = subscriptions.where((s) => s.status == 'cancelled').toList();

                  return TabBarView(
                    children: [
                      _buildList(active, context),
                      _buildList(dueSoon, context),
                      _buildList(overdue, context),
                      _buildList(cancelled, context),
                    ],
                  );
                },
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (err, stack) => Center(child: Text('Error: $err', style: TextStyle(color: context.appColors.expense))),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildList(List<dynamic> subs, BuildContext context) {
    if (subs.isEmpty) {
      return Center(
        child: Text(
          'No subscriptions here.',
          style: TextStyle(color: context.appColors.textSecondary),
        ),
      );
    }
    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: subs.length,
      separatorBuilder: (context, index) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final sub = subs[index];
        final isActive = sub.status == 'active';
        final now = DateTime.now();
        final today = DateTime(now.year, now.month, now.day);
        final isOverdue = sub.status == 'active' && sub.nextRenewalDate.isBefore(today);
        final isDueSoon = sub.status == 'active' && sub.nextRenewalDate.isAfter(today) && sub.nextRenewalDate.isBefore(today.add(const Duration(days: 7)));
        
        String displayStatus = sub.status.toUpperCase();
        Color statusColor = isActive ? context.appColors.income : context.appColors.expense;
        
        if (isOverdue) {
          displayStatus = 'OVERDUE';
          statusColor = context.appColors.expense;
        } else if (isDueSoon) {
          displayStatus = 'DUE SOON';
          statusColor = Colors.orange;
        }

        return InkWell(
          onTap: () => context.push('/subscriptions/${sub.id}'),
          borderRadius: BorderRadius.circular(16),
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
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: context.appColors.primary.withValues(alpha: 0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(Icons.subscriptions, color: context.appColors.primary),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(sub.name, style: TextStyle(color: context.appColors.textPrimary, fontWeight: FontWeight.bold, fontSize: 16)),
                      const SizedBox(height: 4),
                      Text(
                        'Renews: ${DateFormatter.formatTransactionDate(sub.nextRenewalDate)} • ${sub.billingCycle.toUpperCase()}',
                        style: TextStyle(color: context.appColors.textSecondary, fontSize: 12),
                      ),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      CurrencyFormatter.format(sub.amount),
                      style: TextStyle(color: context.appColors.textPrimary, fontWeight: FontWeight.bold, fontSize: 16),
                    ),
                    const SizedBox(height: 4),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: statusColor.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        displayStatus,
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          color: statusColor,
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
  }
}
