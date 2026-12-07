import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:finance_manager/core/widgets/app_feedback.dart';
import 'package:fluentui_system_icons/fluentui_system_icons.dart';
import '../../../core/theme/app_colors_extension.dart';
import '../../../core/widgets/amount_text.dart';
import '../../../core/widgets/transaction_card.dart';
import '../../transactions/providers/transactions_display_provider.dart';
import '../providers/account_details_provider.dart';
// To access _deleteAccount if needed, or implement it here
import '../../dashboard/providers/dashboard_provider.dart';
import '../../../data/repositories/providers.dart';

class AccountDetailsScreen extends ConsumerWidget {
  final String accountId;

  const AccountDetailsScreen({
    super.key,
    required this.accountId,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final detailsAsync = ref.watch(accountDetailsProvider(accountId));

    return Scaffold(
      backgroundColor: context.appColors.background,
      appBar: AppBar(
        title: const Text('Account Details', style: TextStyle(fontWeight: FontWeight.w600)),
        backgroundColor: context.appColors.background,
        elevation: 0,
        actions: detailsAsync.when(
          skipLoadingOnReload: true,
          data: (details) => details == null ? [] : [
            IconButton(
              icon: const Icon(Icons.edit),
              onPressed: () => context.push('/accounts/edit/${details.account.id}'),
            ),
            IconButton(
              icon: const Icon(Icons.delete),
              onPressed: () => _confirmDeleteAccount(context, ref, details),
            ),
          ],
          loading: () => [],
          error: (_, __) => [],
        ),
      ),
      body: detailsAsync.when(
        skipLoadingOnReload: true,
        data: (details) {
          if (details == null) return const Center(child: Text('Account not found.'));

          final acc = details.account;
          
          return CustomScrollView(
            slivers: [
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Container(
                        width: 72,
                        height: 72,
                        decoration: BoxDecoration(
                          color: Color(acc.color).withValues(alpha: 0.1),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(Icons.account_balance_wallet, color: Color(acc.color), size: 36),
                      ),
                      const SizedBox(height: 16),
                      Text(acc.name, style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold, color: context.appColors.textPrimary)),
                      const SizedBox(height: 4),
                      Text(acc.type.toUpperCase(), style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: context.appColors.textSecondary)),
                      const SizedBox(height: 24),
                      AmountText(
                        amount: acc.currentBalance,
                        style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold, color: context.appColors.textPrimary),
                      ),
                      const SizedBox(height: 8),
                      Text('Current Balance', style: TextStyle(color: context.appColors.textSecondary)),
                      
                      const SizedBox(height: 32),
                      
                      _buildStatsGrid(context, details),
                    ],
                  ),
                ),
              ),
              
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
                sliver: SliverToBoxAdapter(
                  child: Text(
                    'Linked Transactions',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: context.appColors.textPrimary,
                    ),
                  ),
                ),
              ),

              if (details.transactions.isEmpty)
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.all(32.0),
                    child: Center(
                      child: Text('No transactions found for this account.', style: TextStyle(color: context.appColors.textSecondary)),
                    ),
                  ),
                )
              else
                ref.watch(transactionsDisplayProvider(details.transactions)).when(
                  skipLoadingOnReload: true,
                  data: (displayData) => SliverPadding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    sliver: SliverList(
                      delegate: SliverChildBuilderDelegate(
                        (context, index) {
                          final data = displayData[index];
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: TransactionCard(
                              data: data,
                              onTap: () => context.push('/transactions/${data.id}'),
                            ),
                          );
                        },
                        childCount: displayData.length,
                      ),
                    ),
                  ),
                  loading: () => const SliverToBoxAdapter(child: Center(child: CircularProgressIndicator())),
                  error: (err, _) => const SliverToBoxAdapter(child: Center(child: Text('Error loading transactions'))),
                ),
                
              const SliverToBoxAdapter(child: SizedBox(height: 32)),
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(child: Text('Error: $err')),
      ),
    );
  }

  Widget _buildStatsGrid(BuildContext context, AccountDetailsMetrics details) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(child: _buildStatCard(context, 'Total Income', details.totalIncome, context.appColors.income, FluentIcons.arrow_download_24_regular)),
            const SizedBox(width: 16),
            Expanded(child: _buildStatCard(context, 'Total Expense', details.totalExpense, context.appColors.expense, FluentIcons.arrow_upload_24_regular)),
          ],
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(child: _buildStatCard(context, 'Transfers In', details.transfersIn, context.appColors.transfer, FluentIcons.arrow_left_24_regular)),
            const SizedBox(width: 16),
            Expanded(child: _buildStatCard(context, 'Transfers Out', details.transfersOut, context.appColors.transfer, FluentIcons.arrow_right_24_regular)),
          ],
        ),
      ],
    );
  }

  Widget _buildStatCard(BuildContext context, String title, double amount, Color color, IconData icon) {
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
            children: [
              Icon(icon, size: 16, color: color),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(color: context.appColors.textSecondary, fontSize: 12),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          AmountText(
            amount: amount,
            style: TextStyle(color: context.appColors.textPrimary, fontSize: 16, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmDeleteAccount(BuildContext context, WidgetRef ref, AccountDetailsMetrics details) async {
    if (details.transactions.isNotEmpty) {
      final action = await showDialog<String>(
        context: context,
        builder: (context) => AlertDialog(
          backgroundColor: context.appColors.surface,
          title: Text('Cannot Delete Account', style: TextStyle(color: context.appColors.textPrimary)),
          content: Text(
            'This account has ${details.transactions.length} linked transactions. '
            'To prevent corrupting your financial history, you cannot permanently delete it directly.\n\n'
            'You can Archive this account to hide it from lists, or use the Full Reset option in Settings to wipe all data.',
            style: TextStyle(color: context.appColors.textSecondary),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, 'cancel'),
              child: Text('Cancel', style: TextStyle(color: context.appColors.textSecondary)),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context, 'archive'),
              child: Text('Archive', style: TextStyle(color: context.appColors.primary)),
            ),
          ],
        ),
      );
      
      if (action == 'archive' && context.mounted) {
        try {
          final repo = ref.read(accountRepositoryProvider);
          final updated = details.account.copyWith(deletedAt: DateTime.now());
          await repo.updateAccount(updated);
          ref.invalidate(accountsProvider);
          
          if (context.mounted) {
            AppFeedback.success(context, title: 'Account archived', message: 'This account was archived because it has transaction history.');
            context.pop(); // Go back
          }
        } catch (e) {
          if (context.mounted) {
            AppFeedback.error(context, title: 'Archive failed', message: e.toString());
          }
        }
      }
      return;
    }

    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: context.appColors.surface,
        title: Text('Delete Account', style: TextStyle(color: context.appColors.textPrimary)),
        content: Text('Are you sure you want to delete this account? This action cannot be undone.', style: TextStyle(color: context.appColors.textSecondary)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text('Cancel', style: TextStyle(color: context.appColors.textSecondary)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text('Delete', style: TextStyle(color: context.appColors.expense)),
          ),
        ],
      ),
    );

    if (confirm == true && context.mounted) {
      // Deleting directly is fine if no transactions exist.
      // Assuming ref.read(accountRepositoryProvider) has deleteAccount, which it does based on accounts_screen.dart
      try {
        final repo = ref.read(accountRepositoryProvider);
        await repo.deleteAccount(details.account.id);
        ref.invalidate(accountsProvider);
        
        if (context.mounted) {
          AppFeedback.success(context, title: 'Account removed', message: 'The account was removed and balances were recalculated.');
          context.pop(); // Go back
        }
      } catch (e) {
        if (context.mounted) {
          AppFeedback.error(context, title: 'Delete failed', message: e.toString());
        }
      }
    }
  }
}
