import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:finance_manager/core/theme/app_colors_extension.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../dashboard/providers/dashboard_provider.dart';
import '../../../data/models/account_model.dart';

class AccountsScreen extends ConsumerWidget {
  const AccountsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final accountsAsync = ref.watch(accountsProvider);
    final totalBalanceAsync = ref.watch(totalBalanceProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Accounts Summary', style: TextStyle(fontWeight: FontWeight.w600)),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => context.push('/accounts/add'),
          ),
        ],
      ),
      body: accountsAsync.when(
        skipLoadingOnReload: true,
        data: (accounts) {
          if (accounts.isEmpty) {
            return Center(
              child: Text('No accounts found.', style: TextStyle(color: context.appColors.textSecondary)),
            );
          }

          final grouped = <String, List<AccountModel>>{};
          for (final acc in accounts) {
            final type = acc.type.toUpperCase();
            grouped.putIfAbsent(type, () => []).add(acc);
          }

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
                      boxShadow: [
                        BoxShadow(
                          color: context.appColors.primary.withValues(alpha: 0.3),
                          blurRadius: 16,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        Text(
                          'Total Net Worth',
                          style: TextStyle(color: context.appColors.textPrimary.withValues(alpha: 0.9), fontSize: 14),
                        ),
                        const SizedBox(height: 8),
                        totalBalanceAsync.when(
                          skipLoadingOnReload: true,
                          data: (val) => Text(
                            CurrencyFormatter.format(val),
                            style: TextStyle(
                              color: context.appColors.textPrimary,
                              fontSize: 32,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          loading: () => const CircularProgressIndicator(),
                          error: (_, __) => const Text('Error'),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              ...grouped.entries.map((entry) {
                final type = entry.key;
                final typeAccounts = entry.value;
                final typeTotal = typeAccounts.fold<double>(0.0, (sum, acc) => sum + acc.currentBalance);
                
                return SliverMainAxisGroup(
                  slivers: [
                    SliverPadding(
                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                      sliver: SliverToBoxAdapter(
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              type,
                              style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold, color: context.appColors.textSecondary),
                            ),
                            Text(
                              CurrencyFormatter.format(typeTotal),
                              style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),
                      ),
                    ),
                    SliverPadding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      sliver: SliverList(
                        delegate: SliverChildBuilderDelegate(
                          (context, index) {
                            final acc = typeAccounts[index];
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 12),
                              child: GestureDetector(
                                onTap: () => context.push('/accounts/${acc.id}'),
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
                                          color: Color(acc.color).withValues(alpha: 0.1),
                                          shape: BoxShape.circle,
                                        ),
                                        child: Icon(Icons.account_balance_wallet, color: Color(acc.color)),
                                      ),
                                      const SizedBox(width: 16),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text(acc.name, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
                                            if (acc.remoteId != null) 
                                              Text('Synced', style: TextStyle(color: context.appColors.income, fontSize: 10)),
                                          ],
                                        ),
                                      ),
                                      Text(
                                        CurrencyFormatter.format(acc.currentBalance),
                                        style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          },
                          childCount: typeAccounts.length,
                        ),
                      ),
                    ),
                  ],
                );
              }),
              const SliverToBoxAdapter(child: SizedBox(height: 32)),
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => const Center(child: Text('Error loading accounts')),
      ),
    );
  }
}
