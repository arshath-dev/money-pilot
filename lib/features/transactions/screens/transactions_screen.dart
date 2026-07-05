import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:finance_manager/core/theme/app_colors_extension.dart';
import '../../../core/utils/safe_first.dart';
import '../../../core/widgets/transaction_card.dart';
import '../../dashboard/providers/dashboard_provider.dart';
import '../../categories/providers/categories_provider.dart';
import '../../../data/models/transaction_model.dart';
import '../../../data/repositories/providers.dart';

// Provider for all transactions
final allTransactionsProvider = FutureProvider<List<TransactionModel>>((ref) async {
  final repo = ref.watch(transactionRepositoryProvider);
  return await repo.getTransactions();
});

class TransactionsScreen extends ConsumerWidget {
  const TransactionsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final transactionsAsync = ref.watch(allTransactionsProvider);
    final accountsAsync = ref.watch(accountsProvider);
    
    return Scaffold(
      backgroundColor: context.appColors.background,
      appBar: AppBar(
        title: Text('Transactions', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 24, color: context.appColors.textPrimary)),
        backgroundColor: context.appColors.background,
        elevation: 0,
        actions: [
          IconButton(
            icon: Icon(Icons.filter_list, color: context.appColors.textPrimary),
            onPressed: () {},
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: TextField(
              decoration: InputDecoration(
                hintText: 'Search transactions...',
                hintStyle: TextStyle(color: context.appColors.textSecondary),
                prefixIcon: Icon(Icons.search, color: context.appColors.textSecondary),
                filled: true,
                fillColor: context.appColors.surface,
                contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(24),
                  borderSide: BorderSide(color: context.appColors.border),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(24),
                  borderSide: BorderSide(color: context.appColors.border),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(24),
                  borderSide: BorderSide(color: context.appColors.primary),
                ),
              ),
            ),
          ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: [
                _buildFilterChip(context, 'Action'),
                const SizedBox(width: 8),
                _buildFilterChip(context, 'Life Area'),
                const SizedBox(width: 8),
                _buildFilterChip(context, 'Need/Want'),
                const SizedBox(width: 8),
                _buildFilterChip(context, 'Date'),
              ],
            ),
          ),
          Expanded(
            child: transactionsAsync.when(
              data: (transactions) {
                if (transactions.isEmpty) {
                  return Center(
                    child: Text(
                      'No transactions found.',
                      style: TextStyle(color: context.appColors.textSecondary),
                    ),
                  );
                }
                return ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: transactions.length,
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
              error: (err, _) => const Center(child: Text('Error loading transactions')),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip(BuildContext context, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: context.appColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: context.appColors.border),
      ),
      child: Text(
        label,
        style: TextStyle(color: context.appColors.textSecondary, fontSize: 13),
      ),
    );
  }
}
