import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fluentui_system_icons/fluentui_system_icons.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors_extension.dart';
import '../models/transaction_filter_state.dart';
import '../providers/transactions_provider.dart';

class TransactionFiltersScreen extends ConsumerWidget {
  const TransactionFiltersScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final filterState = ref.watch(transactionFilterProvider);
    final notifier = ref.read(transactionFilterProvider.notifier);

    return Scaffold(
      backgroundColor: context.appColors.background,
      appBar: AppBar(
        title: Text('Filters', style: TextStyle(color: context.appColors.textPrimary)),
        backgroundColor: context.appColors.background,
        elevation: 0,
        leading: IconButton(
          icon: Icon(FluentIcons.dismiss_24_regular, color: context.appColors.textPrimary),
          onPressed: () => context.pop(),
        ),
        actions: [
          TextButton(
            onPressed: () {
              notifier.reset();
            },
            child: const Text('Reset'),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _buildSectionTitle(context, 'Transaction Type'),
          _buildTypeChips(context, filterState, notifier),
          const SizedBox(height: 24),

          _buildSectionTitle(context, 'Date Range'),
          _buildDateRangeChips(context, filterState, notifier),
          const SizedBox(height: 24),

          _buildSectionTitle(context, 'Advanced Options'),
          SwitchListTile(
            title: Text('Business Only', style: TextStyle(color: context.appColors.textPrimary)),
            subtitle: Text('Exclude personal transactions', style: TextStyle(color: context.appColors.textSecondary, fontSize: 13)),
            value: filterState.businessOnly,
            onChanged: (val) => notifier.updateState(filterState.copyWith(businessOnly: val)),
            activeTrackColor: context.appColors.primary,
          ),
          SwitchListTile(
            title: Text('Exclude Transfers', style: TextStyle(color: context.appColors.textPrimary)),
            subtitle: Text('Hide account transfers', style: TextStyle(color: context.appColors.textSecondary, fontSize: 13)),
            value: filterState.excludeTransfers,
            onChanged: (val) => notifier.updateState(filterState.copyWith(excludeTransfers: val)),
            activeTrackColor: context.appColors.primary,
          ),
          const SizedBox(height: 24),

          _buildSectionTitle(context, 'Sort By'),
          _buildSortChips(context, filterState, notifier),
          const SizedBox(height: 48),

          ElevatedButton(
            onPressed: () => context.pop(),
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 16),
              backgroundColor: context.appColors.primary,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            child: const Text('Apply Filters', style: TextStyle(fontSize: 16, color: Colors.white, fontWeight: FontWeight.bold)),
          ),
          const SizedBox(height: 32),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(BuildContext context, String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Text(
        title,
        style: TextStyle(
          color: context.appColors.textPrimary,
          fontSize: 16,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _buildTypeChips(BuildContext context, TransactionFilterState state, TransactionFilterNotifier notifier) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        _buildChip(
          context,
          label: 'All',
          isSelected: state.type == null,
          onTap: () => notifier.updateState(state.copyWith(type: '')),
        ),
        _buildChip(
          context,
          label: 'Income',
          isSelected: state.type == 'income',
          onTap: () => notifier.updateState(state.copyWith(type: 'income')),
        ),
        _buildChip(
          context,
          label: 'Expense',
          isSelected: state.type == 'expense',
          onTap: () => notifier.updateState(state.copyWith(type: 'expense')),
        ),
        _buildChip(
          context,
          label: 'Transfer',
          isSelected: state.type == 'transfer',
          onTap: () => notifier.updateState(state.copyWith(type: 'transfer')),
        ),
      ],
    );
  }

  Widget _buildDateRangeChips(BuildContext context, TransactionFilterState state, TransactionFilterNotifier notifier) {
    final ranges = {
      TransactionDateRange.today: 'Today',
      TransactionDateRange.thisWeek: 'This Week',
      TransactionDateRange.thisMonth: 'This Month',
      TransactionDateRange.lastMonth: 'Last Month',
      TransactionDateRange.thisYear: 'This Year',
      TransactionDateRange.allTime: 'All Time',
    };

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: ranges.entries.map((e) {
        return _buildChip(
          context,
          label: e.value,
          isSelected: state.dateRange == e.key,
          onTap: () => notifier.updateState(state.copyWith(dateRange: e.key)),
        );
      }).toList(),
    );
  }

  Widget _buildSortChips(BuildContext context, TransactionFilterState state, TransactionFilterNotifier notifier) {
    final sorts = {
      TransactionSortOption.dateNewest: 'Newest First',
      TransactionSortOption.dateOldest: 'Oldest First',
      TransactionSortOption.amountHighToLow: 'Amount (High-Low)',
      TransactionSortOption.amountLowToHigh: 'Amount (Low-High)',
      TransactionSortOption.titleAZ: 'Title (A-Z)',
    };

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: sorts.entries.map((e) {
        return _buildChip(
          context,
          label: e.value,
          isSelected: state.sortOption == e.key,
          onTap: () => notifier.updateState(state.copyWith(sortOption: e.key)),
        );
      }).toList(),
    );
  }

  Widget _buildChip(BuildContext context, {required String label, required bool isSelected, required VoidCallback onTap}) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? context.appColors.primary : context.appColors.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: isSelected ? context.appColors.primary : context.appColors.border),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? Colors.white : context.appColors.textPrimary,
            fontSize: 14,
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
          ),
        ),
      ),
    );
  }
}
