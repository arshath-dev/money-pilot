import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:fluentui_system_icons/fluentui_system_icons.dart';
import 'package:finance_manager/core/theme/app_colors_extension.dart';
import '../../../core/widgets/transaction_card.dart';
import '../providers/transactions_display_provider.dart';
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
    
    return Scaffold(
      backgroundColor: context.appColors.background,
      appBar: AppBar(
        title: Text('Transactions', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 24, color: context.appColors.textPrimary)),
        backgroundColor: context.appColors.background,
        elevation: 0,
        actions: [
          IconButton(
            icon: Icon(FluentIcons.filter_24_regular, color: context.appColors.textPrimary),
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
                prefixIcon: Icon(FluentIcons.search_24_regular, color: context.appColors.textSecondary),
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
                final displayDataAsync = ref.watch(transactionsDisplayProvider(transactions));
                return displayDataAsync.when(
                  data: (displayData) {
                    return ListView.separated(
                      padding: const EdgeInsets.all(16),
                      itemCount: displayData.length,
                      separatorBuilder: (context, index) => const SizedBox(height: 12),
                      itemBuilder: (context, index) {
                        final data = displayData[index];
                        return TransactionCard(
                          data: data,
                          onTap: () => context.push('/transactions/${data.id}'),
                        );
                      },
                    );
                  },
                  loading: () => const Center(child: CircularProgressIndicator()),
                  error: (err, stack) => Center(child: Text('Error mapping transactions: $err')),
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
