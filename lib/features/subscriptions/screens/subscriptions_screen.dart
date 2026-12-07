import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:finance_manager/core/theme/app_colors_extension.dart';
import 'package:fluentui_system_icons/fluentui_system_icons.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../core/utils/date_formatter.dart';
import '../providers/subscriptions_provider.dart';
import '../../dashboard/providers/dashboard_provider.dart';

class SubscriptionsScreen extends ConsumerStatefulWidget {
  const SubscriptionsScreen({super.key});

  @override
  ConsumerState<SubscriptionsScreen> createState() => _SubscriptionsScreenState();
}

class _SubscriptionsScreenState extends ConsumerState<SubscriptionsScreen> {
  String _searchQuery = '';
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  double _normalizeToMonthly(double amount, String cycle) {
    switch (cycle.toLowerCase()) {
      case 'weekly':
        return amount * 52 / 12;
      case 'quarterly':
        return amount / 3;
      case 'yearly':
        return amount / 12;
      case 'monthly':
      default:
        return amount;
    }
  }

  @override
  Widget build(BuildContext context) {
    final subscriptionsAsync = ref.watch(subscriptionsProvider);
    final accountsAsync = ref.watch(accountsProvider);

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
      body: subscriptionsAsync.when(
        skipLoadingOnReload: true,
        data: (subscriptions) {
          // Calculate stats
          final activeSubs = subscriptions.where((s) => s.status == 'active').toList();
          final monthlyCost = activeSubs.fold<double>(0, (sum, sub) => sum + _normalizeToMonthly(sub.amount, sub.billingCycle));
          final yearlyCost = monthlyCost * 12;

          final now = DateTime.now();
          final today = DateTime(now.year, now.month, now.day);
          final in7Days = today.add(const Duration(days: 7));
          
          final renewingSoonCount = activeSubs.where((s) => s.nextRenewalDate.isAfter(today.subtract(const Duration(days: 1))) && s.nextRenewalDate.isBefore(in7Days)).length;

          // Filter by search
          final filteredSubs = subscriptions.where((s) {
            return s.name.toLowerCase().contains(_searchQuery.toLowerCase());
          }).toList();

          final active = filteredSubs.where((s) => s.status == 'active' && !s.nextRenewalDate.isBefore(today)).toList();
          final dueSoon = filteredSubs.where((s) => s.status == 'active' && !s.nextRenewalDate.isBefore(today) && s.nextRenewalDate.isBefore(in7Days)).toList();
          final overdue = filteredSubs.where((s) => s.status == 'active' && s.nextRenewalDate.isBefore(today)).toList();
          final paused = filteredSubs.where((s) => s.status == 'paused').toList();
          final cancelled = filteredSubs.where((s) => s.status == 'cancelled').toList();

          return DefaultTabController(
            length: 5,
            child: Column(
              children: [
                // Summary Cards
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Expanded(child: _buildStatCard(context, 'Monthly Cost', CurrencyFormatter.format(monthlyCost), context.appColors.primary)),
                          const SizedBox(width: 16),
                          Expanded(child: _buildStatCard(context, 'Yearly Cost', CurrencyFormatter.format(yearlyCost), context.appColors.income)),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(child: _buildStatCard(context, 'Active Subs', activeSubs.length.toString(), context.appColors.textPrimary)),
                          const SizedBox(width: 16),
                          Expanded(child: _buildStatCard(context, 'Renewing Soon', renewingSoonCount.toString(), Colors.orange)),
                        ],
                      ),
                    ],
                  ),
                ),
                // Search Bar
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  child: TextField(
                    controller: _searchController,
                    onChanged: (val) => setState(() => _searchQuery = val),
                    style: TextStyle(color: context.appColors.textPrimary),
                    decoration: InputDecoration(
                      hintText: 'Search subscriptions...',
                      hintStyle: TextStyle(color: context.appColors.textSecondary),
                      prefixIcon: Icon(FluentIcons.search_24_regular, color: context.appColors.textSecondary),
                      filled: true,
                      fillColor: context.appColors.surface,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: BorderSide.none,
                      ),
                      contentPadding: const EdgeInsets.symmetric(vertical: 0),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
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
                      Tab(text: 'Paused'),
                      Tab(text: 'Cancelled'),
                    ],
                  ),
                ),
                Expanded(
                  child: TabBarView(
                    children: [
                      _buildList(active, context, accountsAsync),
                      _buildList(dueSoon, context, accountsAsync),
                      _buildList(overdue, context, accountsAsync),
                      _buildList(paused, context, accountsAsync),
                      _buildList(cancelled, context, accountsAsync),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, stack) => Center(child: Text('Error: $err', style: TextStyle(color: context.appColors.expense))),
      ),
    );
  }

  Widget _buildStatCard(BuildContext context, String title, String value, Color valueColor) {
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
          Text(title, style: TextStyle(color: context.appColors.textSecondary, fontSize: 12)),
          const SizedBox(height: 4),
          Text(value, style: TextStyle(color: valueColor, fontWeight: FontWeight.bold, fontSize: 18)),
        ],
      ),
    );
  }

  Widget _buildList(List<dynamic> subs, BuildContext context, AsyncValue<List<dynamic>> accountsAsync) {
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
        final isPaused = sub.status == 'paused';
        final now = DateTime.now();
        final today = DateTime(now.year, now.month, now.day);
        final isOverdue = isActive && sub.nextRenewalDate.isBefore(today);
        final isDueSoon = isActive && !sub.nextRenewalDate.isBefore(today) && sub.nextRenewalDate.isBefore(today.add(const Duration(days: 7)));
        
        final daysLeft = sub.nextRenewalDate.difference(today).inDays;
        String daysLeftText = '';
        if (isActive) {
          if (daysLeft < 0) {
            daysLeftText = '${daysLeft.abs()} days overdue';
          } else if (daysLeft == 0) {
            daysLeftText = 'Renews today';
          } else {
            daysLeftText = 'Renews in $daysLeft days';
          }
        }
        
        String displayStatus = sub.status.toUpperCase();
        Color statusColor = isActive ? context.appColors.income : (isPaused ? Colors.orange : context.appColors.expense);
        
        if (isOverdue) {
          displayStatus = 'OVERDUE';
          statusColor = context.appColors.expense;
        } else if (isDueSoon) {
          displayStatus = 'DUE SOON';
          statusColor = Colors.orange;
        }

        String accountName = 'Unknown Account';
        accountsAsync.whenData((accounts) {
          final acc = accounts.where((a) => a.id == sub.accountId).firstOrNull;
          if (acc != null) accountName = acc.name;
        });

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
                        'Date: ${DateFormatter.formatTransactionDate(sub.nextRenewalDate)} • ${sub.billingCycle.toUpperCase()}',
                        style: TextStyle(color: context.appColors.textSecondary, fontSize: 12),
                      ),
                      if (isActive)
                        Padding(
                          padding: const EdgeInsets.only(top: 2),
                          child: Text(
                            daysLeftText,
                            style: TextStyle(color: statusColor, fontSize: 12, fontWeight: FontWeight.w500),
                          ),
                        ),
                      Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Row(
                          children: [
                            Icon(FluentIcons.wallet_16_regular, size: 14, color: context.appColors.textSecondary),
                            const SizedBox(width: 4),
                            Text(accountName, style: TextStyle(color: context.appColors.textSecondary, fontSize: 12)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      CurrencyFormatter.format(sub.amount),
                      style: TextStyle(color: context.appColors.textPrimary, fontWeight: FontWeight.bold, fontSize: 16),
                    ),
                    const SizedBox(height: 8),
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
