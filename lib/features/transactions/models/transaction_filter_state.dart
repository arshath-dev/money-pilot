enum TransactionDateRange {
  today,
  thisWeek,
  thisMonth,
  lastMonth,
  thisYear,
  allTime,
  custom,
}

enum TransactionSortOption {
  dateNewest,
  dateOldest,
  amountHighToLow,
  amountLowToHigh,
  titleAZ,
  titleZA,
  createdNewest,
  updatedNewest,
}

enum TransactionLinkedContextFilter {
  bill,
  subscription,
  pendingPayment,
  wishlist,
  goal,
  investment,
  travel,
  client,
  project,
}

class TransactionFilterState {
  final String searchQuery;
  final TransactionDateRange dateRange;
  final DateTime? customStartDate;
  final DateTime? customEndDate;
  final String? type;
  final Set<String> moneyActions;
  final String? accountId;
  final String? categoryId;
  final String? lifeArea;
  final String? needWantType;
  final String? spendingNature;
  final String? projectId;
  final String? clientId;
  final Set<TransactionLinkedContextFilter> linkedContextFilters;
  final double? minAmount;
  final double? maxAmount;
  final bool businessOnly;
  final bool excludeTransfers;
  final TransactionSortOption sortOption;

  const TransactionFilterState({
    this.searchQuery = '',
    this.dateRange = TransactionDateRange.allTime,
    this.customStartDate,
    this.customEndDate,
    this.type,
    this.moneyActions = const {},
    this.accountId,
    this.categoryId,
    this.lifeArea,
    this.needWantType,
    this.spendingNature,
    this.projectId,
    this.clientId,
    this.linkedContextFilters = const {},
    this.minAmount,
    this.maxAmount,
    this.businessOnly = false,
    this.excludeTransfers = false,
    this.sortOption = TransactionSortOption.dateNewest,
  });

  TransactionFilterState copyWith({
    String? searchQuery,
    TransactionDateRange? dateRange,
    DateTime? customStartDate,
    DateTime? customEndDate,
    String? type,
    Set<String>? moneyActions,
    String? accountId,
    String? categoryId,
    String? lifeArea,
    String? needWantType,
    String? spendingNature,
    String? projectId,
    String? clientId,
    Set<TransactionLinkedContextFilter>? linkedContextFilters,
    double? minAmount,
    double? maxAmount,
    bool? businessOnly,
    bool? excludeTransfers,
    TransactionSortOption? sortOption,
  }) {
    return TransactionFilterState(
      searchQuery: searchQuery ?? this.searchQuery,
      dateRange: dateRange ?? this.dateRange,
      customStartDate: customStartDate ?? this.customStartDate,
      customEndDate: customEndDate ?? this.customEndDate,
      type: type == '' ? null : (type ?? this.type),
      moneyActions: moneyActions ?? this.moneyActions,
      accountId: accountId == '' ? null : (accountId ?? this.accountId),
      categoryId: categoryId == '' ? null : (categoryId ?? this.categoryId),
      lifeArea: lifeArea == '' ? null : (lifeArea ?? this.lifeArea),
      needWantType: needWantType == '' ? null : (needWantType ?? this.needWantType),
      spendingNature: spendingNature == '' ? null : (spendingNature ?? this.spendingNature),
      projectId: projectId == '' ? null : (projectId ?? this.projectId),
      clientId: clientId == '' ? null : (clientId ?? this.clientId),
      linkedContextFilters: linkedContextFilters ?? this.linkedContextFilters,
      minAmount: minAmount == -1 ? null : (minAmount ?? this.minAmount),
      maxAmount: maxAmount == -1 ? null : (maxAmount ?? this.maxAmount),
      businessOnly: businessOnly ?? this.businessOnly,
      excludeTransfers: excludeTransfers ?? this.excludeTransfers,
      sortOption: sortOption ?? this.sortOption,
    );
  }
}
