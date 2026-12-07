import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../data/models/transaction_model.dart';
import '../../../data/repositories/providers.dart';
import '../models/transaction_filter_state.dart';
import '../../../core/utils/spending_nature.dart';

final transactionFilterProvider = NotifierProvider<TransactionFilterNotifier, TransactionFilterState>(TransactionFilterNotifier.new);

class TransactionFilterNotifier extends Notifier<TransactionFilterState> {
  @override
  TransactionFilterState build() => const TransactionFilterState();

  void updateState(TransactionFilterState newState) => state = newState;
  void reset() => state = const TransactionFilterState();
}

// RESTORE: transactionsProvider must return ALL transactions without UI filters so analytics/math doesn't break.
final transactionsProvider = FutureProvider<List<TransactionModel>>((ref) async {
  final repo = ref.watch(transactionRepositoryProvider);
  return await repo.getTransactions();
});

final filteredTransactionsProvider = FutureProvider<List<TransactionModel>>((ref) async {
  var transactions = await ref.watch(transactionsProvider.future);
  final filterState = ref.watch(transactionFilterProvider);

  // Search
  final query = filterState.searchQuery.toLowerCase().trim();
  if (query.isNotEmpty) {
    transactions = transactions.where((t) {
      final titleMatch = t.title?.toLowerCase().contains(query) ?? false;
      final noteMatch = t.note?.toLowerCase().contains(query) ?? false;
      final actionMatch = t.moneyAction.toLowerCase().contains(query);
      return titleMatch || noteMatch || actionMatch;
    }).toList();
  }

  // Type
  if (filterState.type != null) {
    transactions = transactions.where((t) => t.type == filterState.type).toList();
  }
  
  // Exclude Transfers
  if (filterState.excludeTransfers) {
    transactions = transactions.where((t) => t.type != 'transfer').toList();
  }

  // Money Actions
  if (filterState.moneyActions.isNotEmpty) {
    transactions = transactions.where((t) => filterState.moneyActions.contains(t.moneyAction)).toList();
  }

  // Account
  if (filterState.accountId != null) {
    transactions = transactions.where((t) => t.accountId == filterState.accountId || t.toAccountId == filterState.accountId).toList();
  }

  // Category
  if (filterState.categoryId != null) {
    transactions = transactions.where((t) => t.categoryId == filterState.categoryId).toList();
  }

  // Life Area
  if (filterState.lifeArea != null) {
    transactions = transactions.where((t) => t.lifeArea == filterState.lifeArea).toList();
  }

  // Need / Want Type
  if (filterState.needWantType != null) {
    transactions = transactions.where((t) => t.needWantType == filterState.needWantType).toList();
  }

  // Spending Nature
  if (filterState.spendingNature != null) {
    // Old records may say 'Fixed' or 'Variable'; compare normalized values.
    final wanted = normalizeSpendingNature(filterState.spendingNature) ?? filterState.spendingNature;
    transactions = transactions.where((t) => (normalizeSpendingNature(t.spendingNature) ?? t.spendingNature) == wanted).toList();
  }

  // Business Only
  if (filterState.businessOnly) {
    transactions = transactions.where((t) {
      return t.lifeArea == 'Business' ||
             t.linkedClientId != null ||
             t.linkedProjectId != null ||
             t.moneyAction == 'client_payment' ||
             t.moneyAction == 'business_expense' ||
             t.moneyAction == 'project_expense';
    }).toList();
  }

  // Project ID
  if (filterState.projectId != null) {
    transactions = transactions.where((t) => t.linkedProjectId == filterState.projectId).toList();
  }

  // Client ID
  if (filterState.clientId != null) {
    transactions = transactions.where((t) => t.linkedClientId == filterState.clientId).toList();
  }

  // Linked Context Filters
  if (filterState.linkedContextFilters.isNotEmpty) {
    transactions = transactions.where((t) {
      for (final contextFilter in filterState.linkedContextFilters) {
        switch (contextFilter) {
          case TransactionLinkedContextFilter.bill:
            if (t.linkedBillId != null) return true;
            break;
          case TransactionLinkedContextFilter.subscription:
            if (t.linkedSubscriptionId != null) return true;
            break;
          case TransactionLinkedContextFilter.pendingPayment:
            if (t.linkedPendingPaymentId != null) return true;
            break;
          case TransactionLinkedContextFilter.wishlist:
            if (t.linkedWishlistId != null) return true;
            break;
          case TransactionLinkedContextFilter.goal:
            break; // No linkedGoalId yet
          case TransactionLinkedContextFilter.investment:
            if (t.linkedInvestmentId != null) return true;
            break;
          case TransactionLinkedContextFilter.travel:
            if (t.linkedTravelId != null) return true;
            break;
          case TransactionLinkedContextFilter.client:
            if (t.linkedClientId != null) return true;
            break;
          case TransactionLinkedContextFilter.project:
            if (t.linkedProjectId != null) return true;
            break;
        }
      }
      return false; // MUST match at least one (OR logic)
    }).toList();
  }

  // Amount Range
  if (filterState.minAmount != null) {
    transactions = transactions.where((t) => t.amount.abs() >= filterState.minAmount!).toList();
  }
  if (filterState.maxAmount != null) {
    transactions = transactions.where((t) => t.amount.abs() <= filterState.maxAmount!).toList();
  }

  // Date Range
  final now = DateTime.now();
  switch (filterState.dateRange) {
    case TransactionDateRange.today:
      final startOfDay = DateTime(now.year, now.month, now.day);
      transactions = transactions.where((t) => t.date.isAfter(startOfDay.subtract(const Duration(milliseconds: 1)))).toList();
      break;
    case TransactionDateRange.thisWeek:
      final startOfWeek = now.subtract(Duration(days: now.weekday - 1));
      final startOfWeekDay = DateTime(startOfWeek.year, startOfWeek.month, startOfWeek.day);
      transactions = transactions.where((t) => t.date.isAfter(startOfWeekDay.subtract(const Duration(milliseconds: 1)))).toList();
      break;
    case TransactionDateRange.thisMonth:
      final startOfMonth = DateTime(now.year, now.month, 1);
      transactions = transactions.where((t) => t.date.isAfter(startOfMonth.subtract(const Duration(milliseconds: 1)))).toList();
      break;
    case TransactionDateRange.lastMonth:
      final startOfLastMonth = DateTime(now.year, now.month - 1, 1);
      final endOfLastMonth = DateTime(now.year, now.month, 0, 23, 59, 59);
      transactions = transactions.where((t) => 
        t.date.isAfter(startOfLastMonth.subtract(const Duration(milliseconds: 1))) && 
        t.date.isBefore(endOfLastMonth.add(const Duration(milliseconds: 1)))
      ).toList();
      break;
    case TransactionDateRange.thisYear:
      final startOfYear = DateTime(now.year, 1, 1);
      transactions = transactions.where((t) => t.date.isAfter(startOfYear.subtract(const Duration(milliseconds: 1)))).toList();
      break;
    case TransactionDateRange.custom:
      if (filterState.customStartDate != null) {
        transactions = transactions.where((t) => t.date.isAfter(filterState.customStartDate!.subtract(const Duration(milliseconds: 1)))).toList();
      }
      if (filterState.customEndDate != null) {
        final endOfDay = DateTime(filterState.customEndDate!.year, filterState.customEndDate!.month, filterState.customEndDate!.day, 23, 59, 59);
        transactions = transactions.where((t) => t.date.isBefore(endOfDay.add(const Duration(milliseconds: 1)))).toList();
      }
      break;
    case TransactionDateRange.allTime:
      break;
  }

  // Sort
  transactions.sort((a, b) {
    switch (filterState.sortOption) {
      case TransactionSortOption.dateNewest:
        return b.date.compareTo(a.date);
      case TransactionSortOption.dateOldest:
        return a.date.compareTo(b.date);
      case TransactionSortOption.amountHighToLow:
        return b.amount.compareTo(a.amount);
      case TransactionSortOption.amountLowToHigh:
        return a.amount.compareTo(b.amount);
      case TransactionSortOption.titleAZ:
        return (a.title ?? '').compareTo(b.title ?? '');
      case TransactionSortOption.titleZA:
        return (b.title ?? '').compareTo(a.title ?? '');
      case TransactionSortOption.createdNewest:
        return b.createdAt.compareTo(a.createdAt);
      case TransactionSortOption.updatedNewest:
        return b.updatedAt.compareTo(a.updatedAt);
    }
  });

  return transactions;
});
