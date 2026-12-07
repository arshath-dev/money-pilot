import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:fluentui_system_icons/fluentui_system_icons.dart';
import 'package:finance_manager/core/theme/app_colors_extension.dart';
import '../../../core/widgets/transaction_card.dart';
import '../providers/transactions_display_provider.dart';
import '../providers/transactions_provider.dart';
import '../models/transaction_filter_state.dart';

import '../widgets/quick_add_bottom_sheet.dart';

class TransactionsScreen extends ConsumerStatefulWidget {
  final Map<String, String>? queryParams;
  const TransactionsScreen({super.key, this.queryParams});

  @override
  ConsumerState<TransactionsScreen> createState() => _TransactionsScreenState();
}

class _TransactionsScreenState extends ConsumerState<TransactionsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (widget.queryParams != null && widget.queryParams!.isNotEmpty) {
        final filterState = ref.read(transactionFilterProvider);
        var newState = filterState;
        
        final needWantType = widget.queryParams!['needWantType'];
        if (needWantType != null) {
          newState = newState.copyWith(needWantType: needWantType == 'all' ? null : needWantType);
        }
        
        final spendingNature = widget.queryParams!['spendingNature'];
        if (spendingNature != null) {
          newState = newState.copyWith(spendingNature: spendingNature == 'all' ? null : spendingNature);
        }
        
        final type = widget.queryParams!['type'];
        if (type != null) {
          newState = newState.copyWith(type: type == 'all' ? null : type);
        }

        final moneyAction = widget.queryParams!['moneyAction'];
        if (moneyAction != null) {
          newState = newState.copyWith(moneyActions: moneyAction == 'all' ? {} : {moneyAction});
        }

        final businessOnly = widget.queryParams!['businessOnly'];
        if (businessOnly == 'true') {
          newState = newState.copyWith(businessOnly: true);
        }

        final linkedProjectId = widget.queryParams!['linkedProjectId'];
        if (linkedProjectId != null) {
          newState = newState.copyWith(projectId: linkedProjectId);
        }

        final linkedClientId = widget.queryParams!['linkedClientId'];
        if (linkedClientId != null) {
          newState = newState.copyWith(clientId: linkedClientId);
        }

        ref.read(transactionFilterProvider.notifier).updateState(newState);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final transactionsAsync = ref.watch(filteredTransactionsProvider);
    final filterState = ref.watch(transactionFilterProvider);
    final filterNotifier = ref.read(transactionFilterProvider.notifier);
    
    return Scaffold(
      backgroundColor: context.appColors.background,
      appBar: AppBar(
        title: Text('Transactions', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 24, color: context.appColors.textPrimary)),
        backgroundColor: context.appColors.background,
        elevation: 0,
        actions: [
          IconButton(
            icon: Icon(FluentIcons.add_24_regular, color: context.appColors.textPrimary),
            onPressed: () {
              showModalBottomSheet(
                context: context,
                isScrollControlled: true,
                backgroundColor: Colors.transparent,
                builder: (context) => const QuickAddBottomSheet(),
              );
            },
          ),
          IconButton(
            icon: Icon(FluentIcons.filter_24_regular, color: context.appColors.textPrimary),
            onPressed: () => context.push('/transactions/filters'),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: TextField(
              onChanged: (val) => filterNotifier.updateState(filterState.copyWith(searchQuery: val)),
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
          
          if (_hasActiveFilters(filterState))
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(
                children: _buildActiveFilterChips(context, filterState, filterNotifier),
              ),
            ),
            
          Expanded(
            child: transactionsAsync.when(
              skipLoadingOnReload: true,
              data: (transactions) {
                if (transactions.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(FluentIcons.receipt_24_regular, size: 48, color: context.appColors.textDisabled),
                        const SizedBox(height: 16),
                        Text(
                          _hasActiveFilters(filterState) || filterState.searchQuery.isNotEmpty
                              ? 'No transactions match your filters.'
                              : 'No transactions yet.',
                          style: TextStyle(color: context.appColors.textSecondary, fontSize: 16),
                        ),
                        if (_hasActiveFilters(filterState) || filterState.searchQuery.isNotEmpty) ...[
                          const SizedBox(height: 16),
                          TextButton(
                            onPressed: () => filterNotifier.reset(),
                            child: const Text('Reset filters'),
                          ),
                        ]
                      ],
                    ),
                  );
                }
                final displayDataAsync = ref.watch(transactionsDisplayProvider(transactions));
                return displayDataAsync.when(
                  skipLoadingOnReload: true,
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

  bool _hasActiveFilters(TransactionFilterState state) {
    return state.type != null ||
           state.dateRange != TransactionDateRange.allTime ||
           state.businessOnly ||
           state.excludeTransfers ||
           state.moneyActions.isNotEmpty ||
           state.sortOption != TransactionSortOption.dateNewest;
  }

  List<Widget> _buildActiveFilterChips(BuildContext context, TransactionFilterState state, TransactionFilterNotifier notifier) {
    final List<Widget> chips = [];

    if (state.type != null) {
      chips.add(_buildChip(context, state.type!.toUpperCase(), () => notifier.updateState(state.copyWith(type: ''))));
    }
    if (state.dateRange != TransactionDateRange.allTime) {
      chips.add(_buildChip(context, state.dateRange.name.toUpperCase(), () => notifier.updateState(state.copyWith(dateRange: TransactionDateRange.allTime))));
    }
    if (state.businessOnly) {
      chips.add(_buildChip(context, 'BUSINESS ONLY', () => notifier.updateState(state.copyWith(businessOnly: false))));
    }
    if (state.excludeTransfers) {
      chips.add(_buildChip(context, 'NO TRANSFERS', () => notifier.updateState(state.copyWith(excludeTransfers: false))));
    }
    if (state.sortOption != TransactionSortOption.dateNewest) {
      chips.add(_buildChip(context, 'SORTED', () => notifier.updateState(state.copyWith(sortOption: TransactionSortOption.dateNewest))));
    }
    
    return chips.map((c) => Padding(padding: const EdgeInsets.only(right: 8), child: c)).toList();
  }

  Widget _buildChip(BuildContext context, String label, VoidCallback onRemove) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: context.appColors.primary.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: context.appColors.primary.withValues(alpha: 0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(label, style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: context.appColors.primary)),
          const SizedBox(width: 4),
          GestureDetector(
            onTap: onRemove,
            child: Icon(FluentIcons.dismiss_12_filled, size: 16, color: context.appColors.primary),
          ),
        ],
      ),
    );
  }
}
