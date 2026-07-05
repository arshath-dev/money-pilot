import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:finance_manager/core/theme/app_colors_extension.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../core/utils/safe_first.dart';
import '../../../core/widgets/transaction_card.dart';
import '../providers/dashboard_provider.dart';
import '../providers/command_center_provider.dart';
import '../../categories/providers/categories_provider.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final totalBalanceAsync = ref.watch(totalBalanceProvider); 
    final availableBalanceAsync = ref.watch(availableBalanceProvider);
    final dailySafeSpendAsync = ref.watch(dailySafeSpendProvider);
    final summaryAsync = ref.watch(currentMonthSummaryProvider);
    final recentTxAsync = ref.watch(recentTransactionsProvider);
    final accountsAsync = ref.watch(accountsProvider);
    final actionItemsAsync = ref.watch(commandCenterActionItemsProvider);

    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () async {
            // ignore: unused_result
            ref.refresh(totalBalanceProvider);
            // ignore: unused_result
            ref.refresh(availableBalanceProvider);
            // ignore: unused_result
            ref.refresh(dailySafeSpendProvider);
            // ignore: unused_result
            ref.refresh(currentMonthSummaryProvider);
            // ignore: unused_result
            ref.refresh(recentTransactionsProvider);
            // ignore: unused_result
            ref.refresh(commandCenterActionItemsProvider);
          },
          child: ListView(
            padding: const EdgeInsets.all(24),
            children: [
              // Header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                     crossAxisAlignment: CrossAxisAlignment.start,
                     children: [
                       Text(
                         'Today',
                         style: TextStyle(color: context.appColors.textPrimary, fontSize: 28, fontWeight: FontWeight.bold),
                       ),
                       const SizedBox(height: 4),
                       Text(
                         DateFormat('EEEE, MMMM d').format(DateTime.now()),
                         style: TextStyle(color: context.appColors.textSecondary, fontSize: 14),
                       ),
                     ],
                  ),
                  Row(
                    children: [
                      Container(
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(color: context.appColors.border),
                        ),
                        child: IconButton(
                          icon: Icon(Icons.business_center_outlined, color: context.appColors.primary),
                          onPressed: () => context.push('/business'),
                        ),
                      ),
                      const SizedBox(width: 8),
                      CircleAvatar(
                        backgroundColor: context.appColors.border.withValues(alpha: 0.5),
                        radius: 24,
                        child: Icon(Icons.person_outline, color: context.appColors.textPrimary),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 32),
              
              // Financial Pulse Card
              Container(
                decoration: BoxDecoration(
                  color: context.appColors.primary,
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(24, 24, 24, 16),
                      child: Column(
                         crossAxisAlignment: CrossAxisAlignment.start,
                         children: [
                           const Text(
                             'Confirmed Net Worth',
                             style: TextStyle(color: Colors.white70, fontSize: 14, fontWeight: FontWeight.w500),
                           ),
                           const SizedBox(height: 8),
                           totalBalanceAsync.when(
                             data: (balance) => Text(
                               CurrencyFormatter.format(balance),
                               style: const TextStyle(
                                 color: Colors.white,
                                 fontSize: 32,
                                 fontWeight: FontWeight.bold,
                               ),
                             ),
                             loading: () => const CircularProgressIndicator(color: Colors.white),
                             error: (err, _) => const Text('Error', style: TextStyle(color: Colors.white)),
                           ),
                         ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                      decoration: BoxDecoration(
                        color: context.appColors.primaryDark,
                        borderRadius: const BorderRadius.only(
                          bottomLeft: Radius.circular(24),
                          bottomRight: Radius.circular(24),
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                           Column(
                             crossAxisAlignment: CrossAxisAlignment.start,
                             children: [
                               const Text('Expected Net Worth', style: TextStyle(color: Colors.white70, fontSize: 12)),
                               totalBalanceAsync.when(
                                 data: (balance) => Text(CurrencyFormatter.format(balance), style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14)),
                                 loading: () => const SizedBox.shrink(),
                                 error: (_, __) => const SizedBox.shrink(),
                               ),
                             ],
                           ),
                           Column(
                             crossAxisAlignment: CrossAxisAlignment.end,
                             children: [
                               const Text('Daily Safe Spend', style: TextStyle(color: Colors.white70, fontSize: 12)),
                               dailySafeSpendAsync.when(
                                 data: (val) => Text(CurrencyFormatter.format(val), style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14)),
                                 loading: () => const SizedBox.shrink(),
                                 error: (_, __) => const SizedBox.shrink(),
                               ),
                             ],
                           ),
                        ],
                      ),
                    ),
                  ],
                ),
              ).animate().fadeIn(duration: 500.ms).slideY(begin: 0.1, end: 0, curve: Curves.easeOutCubic),
              const SizedBox(height: 32),
              
              // Quick Actions
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    _buildQuickAction(context, 'Expense', Icons.remove_circle_outline, Colors.red, () => context.push('/transactions/add?type=normal_expense')),
                    const SizedBox(width: 16),
                    _buildQuickAction(context, 'Income', Icons.add_circle_outline, Colors.green, () => context.push('/transactions/add?type=normal_income')),
                    const SizedBox(width: 16),
                    _buildQuickAction(context, 'Transfer', Icons.swap_horiz, Colors.blue, () => context.push('/transactions/add?type=normal_transfer')),
                    const SizedBox(width: 16),
                    _buildQuickAction(context, 'Bill', Icons.receipt_long, Colors.orange, () => context.push('/bills/add')),
                  ],
                ),
              ),
              
              const SizedBox(height: 32),
              
              // Today Agenda
              Text(
                'Today Agenda',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold, color: context.appColors.textPrimary),
              ),
              const SizedBox(height: 16),
              actionItemsAsync.when(
                data: (items) {
                  if (items.isEmpty) {
                    return Container(
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: context.appColors.surface,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: context.appColors.border),
                      ),
                      child: Center(
                        child: Text(
                          'You are all caught up for today!',
                          style: TextStyle(color: context.appColors.textSecondary, fontStyle: FontStyle.italic),
                        ),
                      ),
                    );
                  }
                  return ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: items.length,
                    separatorBuilder: (context, index) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final item = items[index];
                      return _buildAgendaItem(context, item);
                    },
                  );
                },
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (err, _) => Text('Error loading agenda: $err', style: TextStyle(color: context.appColors.expense)),
              ),

              const SizedBox(height: 32),
              
              // Compact Money Metrics
              Text(
                'Money Metrics',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold, color: context.appColors.textPrimary),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: _buildGridCard(context, 'Available Balance', availableBalanceAsync, Icons.money, context.appColors.primary),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: _buildGridCard(context, 'Monthly Left', summaryAsync.whenData((s) => s.income - s.expense), Icons.calculate_outlined, Colors.blue),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: _buildGridCard(context, 'Trading Capital', const AsyncData(0.0), Icons.show_chart, Colors.purple),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: _buildGridCard(context, 'Investment Value', const AsyncData(0.0), Icons.domain, Colors.teal),
                  ),
                ],
              ),
              
              const SizedBox(height: 32),
              
              // Recent Transactions
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Recent Activity',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold, color: context.appColors.textPrimary),
                  ),
                  TextButton(
                    onPressed: () => context.push('/transactions'),
                    child: Text('See All', style: TextStyle(color: context.appColors.primary)),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              recentTxAsync.when(
                data: (transactions) {
                  if (transactions.isEmpty) {
                    return Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24.0),
                        child: Text('No recent transactions', style: TextStyle(color: context.appColors.textSecondary)),
                      ),
                    );
                  }
                  return ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: transactions.length > 5 ? 5 : transactions.length,
                    separatorBuilder: (context, index) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final t = transactions[index];
                      
                      final accountName = accountsAsync.value != null 
                          ? safeFirstWhere(accountsAsync.value!, (a) => a.id == t.accountId)?.name ?? 'Unknown Account'
                          : 'Loading...';
                      
                      return Consumer(
                        builder: (context, ref, child) {
                          final categoriesAsync = ref.watch(categoriesProvider);
                          final catName = categoriesAsync.value != null
                              ? safeFirstWhere(categoriesAsync.value!, (c) => c.id == t.categoryId)?.name ?? 'Unknown Category'
                              : 'Loading...';
                          
                          return TransactionCard(
                            transaction: t,
                            categoryName: catName,
                            accountName: accountName,
                          );
                        },
                      );
                    },
                  );
                },
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (err, _) => const Text('Error loading transactions'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildQuickAction(BuildContext context, String label, IconData icon, Color color, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        width: 80,
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: context.appColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: context.appColors.border),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: color, size: 28),
            const SizedBox(height: 8),
            Text(label, style: TextStyle(color: context.appColors.textPrimary, fontSize: 12, fontWeight: FontWeight.w500)),
          ],
        ),
      ),
    );
  }

  Widget _buildAgendaItem(BuildContext context, CommandCenterActionItem item) {
    Color urgencyColor;
    IconData icon;
    
    switch (item.urgency) {
      case CommandCenterUrgency.overdue:
        urgencyColor = context.appColors.expense;
        icon = Icons.warning_amber_rounded;
        break;
      case CommandCenterUrgency.today:
        urgencyColor = context.appColors.primary;
        icon = Icons.today;
        break;
      case CommandCenterUrgency.tomorrow:
      case CommandCenterUrgency.upcoming:
        urgencyColor = context.appColors.pending;
        icon = Icons.event;
        break;
      default:
        urgencyColor = context.appColors.textSecondary;
        icon = Icons.info_outline;
    }

    return InkWell(
      onTap: () {
        if (item.route != null) {
          context.push(item.route!);
        }
      },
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
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: urgencyColor.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: urgencyColor, size: 20),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(item.title, style: TextStyle(color: context.appColors.textPrimary, fontWeight: FontWeight.bold, fontSize: 15)),
                  const SizedBox(height: 4),
                  Text(item.description, style: TextStyle(color: context.appColors.textSecondary, fontSize: 13)),
                ],
              ),
            ),
            if (item.amount != null) ...[
              const SizedBox(width: 16),
              Text(
                CurrencyFormatter.format(item.amount!),
                style: TextStyle(color: context.appColors.textPrimary, fontWeight: FontWeight.bold, fontSize: 15),
              ),
            ],
            const SizedBox(width: 8),
            Icon(Icons.chevron_right, color: context.appColors.textDisabled),
          ],
        ),
      ),
    );
  }

  Widget _buildGridCard(BuildContext context, String title, AsyncValue<double> asyncVal, IconData icon, Color iconColor) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: context.appColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: context.appColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: iconColor.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: iconColor, size: 20),
          ),
          const SizedBox(height: 16),
          Text(
            title,
            style: TextStyle(color: context.appColors.textSecondary, fontSize: 12),
          ),
          const SizedBox(height: 4),
          asyncVal.when(
            data: (val) => Text(
              CurrencyFormatter.format(val),
              style: TextStyle(color: context.appColors.textPrimary, fontWeight: FontWeight.bold, fontSize: 16),
            ),
            loading: () => SizedBox(
              width: 40, 
              height: 12, 
              child: LinearProgressIndicator(color: context.appColors.border)
            ),
            error: (err, _) => Text('Error', style: TextStyle(color: context.appColors.budgetOverspent)),
          ),
        ],
      ),
    );
  }
}
