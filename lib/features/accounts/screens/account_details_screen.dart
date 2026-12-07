import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:finance_manager/core/widgets/app_feedback.dart';
import 'package:fluentui_system_icons/fluentui_system_icons.dart';
import '../../../core/theme/app_colors_extension.dart';
import '../../../core/widgets/amount_text.dart';
import '../../../core/constants/account_type.dart';
import '../../../core/widgets/app_ui.dart';
import '../../../core/widgets/transaction_card.dart';
import 'accounts_screen.dart' show accountTypeIcon;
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
        title: const Text('Account'),
        backgroundColor: context.appColors.background,
        actions: detailsAsync.when(
          skipLoadingOnReload: true,
          data: (details) => details == null ? [] : [
            IconButton(
              tooltip: 'Edit',
              icon: Icon(FluentIcons.edit_24_regular, color: context.appColors.primaryDark),
              onPressed: () => context.push('/accounts/edit/${details.account.id}'),
            ),
            IconButton(
              tooltip: 'Delete',
              icon: Icon(FluentIcons.delete_24_regular, color: context.appColors.expense),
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
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      IconTile(icon: accountTypeIcon(acc.type), color: Color(acc.color), size: 68, iconSize: 32),
                      const SizedBox(height: 14),
                      Text(acc.name,
                          textAlign: TextAlign.center,
                          style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: context.appColors.textPrimary)),
                      const SizedBox(height: 6),
                      StatusPill(label: AccountType.getDisplayName(acc.type), color: Color(acc.color)),
                      const SizedBox(height: 18),
                      AmountText(
                        amount: acc.currentBalance,
                        style: TextStyle(fontSize: 34, fontWeight: FontWeight.w800, letterSpacing: -0.5, color: context.appColors.textPrimary),
                      ),
                      const SizedBox(height: 4),
                      Text('Current balance', style: TextStyle(color: context.appColors.textSecondary, fontSize: 13, fontWeight: FontWeight.w600)),

                      const SizedBox(height: 22),
                      
                      _buildStatsGrid(context, details),
                    ],
                  ),
                ),
              ),
              
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                sliver: SliverToBoxAdapter(
                  child: SectionHeader(title: 'Transactions', count: details.transactions.length, countColor: context.appColors.primary),
                ),
              ),

              if (details.transactions.isEmpty)
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: AppCard(
                      child: AppEmptyState(
                        icon: FluentIcons.receipt_24_regular,
                        title: 'No transactions yet',
                        message: 'Money in and out of this account shows here.',
                        actionLabel: 'Add transaction',
                        onAction: () => context.push('/add-transaction'),
                      ),
                    ),
                  ),
                )
              else
                ref.watch(transactionsDisplayProvider(details.transactions)).when(
                  skipLoadingOnReload: true,
                  data: (displayData) => SliverPadding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    sliver: SliverList(
                      delegate: SliverChildBuilderDelegate(
                        (context, index) {
                          final data = displayData[index];
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 10),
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
                  loading: () => const SliverPadding(padding: EdgeInsets.symmetric(horizontal: 20), sliver: SliverToBoxAdapter(child: SkeletonList(rows: 3))),
                  error: (err, _) => const SliverToBoxAdapter(child: Center(child: Text('Error loading transactions'))),
                ),
                
              const SliverToBoxAdapter(child: SizedBox(height: 32)),
            ],
          );
        },
        loading: () => const Padding(padding: EdgeInsets.all(20), child: SkeletonList(rows: 4)),
        error: (err, _) => Center(child: Text('Could not load this account: $err')),
      ),
    );
  }

  Widget _buildStatsGrid(BuildContext context, AccountDetailsMetrics details) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(child: _buildStatCard(context, 'Money in', details.totalIncome, context.appColors.income, FluentIcons.arrow_down_left_24_regular)),
            const SizedBox(width: 10),
            Expanded(child: _buildStatCard(context, 'Money out', details.totalExpense, context.appColors.expense, FluentIcons.arrow_up_right_24_regular)),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(child: _buildStatCard(context, 'Transfers in', details.transfersIn, context.appColors.transfer, FluentIcons.arrow_enter_20_regular)),
            const SizedBox(width: 10),
            Expanded(child: _buildStatCard(context, 'Transfers out', details.transfersOut, context.appColors.transfer, FluentIcons.arrow_exit_20_regular)),
          ],
        ),
      ],
    );
  }

  Widget _buildStatCard(BuildContext context, String title, double amount, Color color, IconData icon) {
    return AppCard(
      padding: const EdgeInsets.all(14),
      radius: 18,
      child: Row(
        children: [
          IconTile(icon: icon, color: color, size: 36, iconSize: 18),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(color: context.appColors.textSecondary, fontSize: 12, fontWeight: FontWeight.w600),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                AmountText(
                  amount: amount,
                  style: TextStyle(color: context.appColors.textPrimary, fontSize: 15, fontWeight: FontWeight.w800),
                ),
              ],
            ),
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
