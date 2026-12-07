import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:fluentui_system_icons/fluentui_system_icons.dart';
import 'package:finance_manager/core/theme/app_colors_extension.dart';
import 'package:intl/intl.dart';
import '../../../core/widgets/app_ui.dart';
import '../../../core/widgets/money_text.dart';
import '../../../core/widgets/searchable_picker.dart';
import '../../../core/widgets/transaction_card.dart';
import '../../../core/utils/need_want_type.dart';
import '../../../core/utils/spending_nature.dart';
import '../../settings/providers/settings_provider.dart';
import '../models/transaction_display_data.dart';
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
    final colors = context.appColors;
    final transactionsAsync = ref.watch(filteredTransactionsProvider);
    final filterState = ref.watch(transactionFilterProvider);
    final filterNotifier = ref.read(transactionFilterProvider.notifier);
    final isPrivate = ref.watch(privacyModeProvider);
    final searching = _hasActiveFilters(filterState) || filterState.type != null || filterState.searchQuery.isNotEmpty;
    final extraChips = _buildActiveFilterChips(context, filterState, filterNotifier);

    return Scaffold(
      backgroundColor: colors.background,
      appBar: AppBar(
        title: const Text('Transactions'),
        backgroundColor: colors.background,
        actions: [
          IconButton(
            tooltip: 'Quick add',
            icon: Icon(FluentIcons.flash_24_regular, color: colors.primaryDark),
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
            tooltip: 'Filters',
            onPressed: () => context.push('/transactions/filters'),
            icon: Badge(
              isLabelVisible: _hasAdvancedFilters(filterState),
              smallSize: 8,
              backgroundColor: colors.primary,
              child: Icon(FluentIcons.filter_24_regular, color: colors.primaryDark),
            ),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 10),
            child: TextField(
              onChanged: (val) => filterNotifier.updateState(ref.read(transactionFilterProvider).copyWith(searchQuery: val)),
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                hintText: 'Search transactions',
                prefixIcon: Icon(FluentIcons.search_24_regular, color: colors.textSecondary),
                filled: true,
                fillColor: colors.surface,
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              ),
            ),
          ),

          // Type chips, then any other filters in use.
          SizedBox(
            height: 40,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              children: [
                for (final (type, label) in const [(null, 'All'), ('income', 'Income'), ('expense', 'Expenses'), ('transfer', 'Transfers')])
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(label),
                      selected: filterState.type == type,
                      showCheckmark: false,
                      onSelected: (_) => filterNotifier.updateState(filterState.copyWith(type: type ?? '')),
                    ),
                  ),
                ...extraChips,
              ],
            ),
          ),
          const SizedBox(height: 8),

          Expanded(
            child: transactionsAsync.when(
              skipLoadingOnReload: true,
              data: (transactions) {
                final displayDataAsync = ref.watch(transactionsDisplayProvider(transactions));
                return displayDataAsync.when(
                  skipLoadingOnReload: true,
                  data: (displayData) {
                    final sections = _groupByDay(displayData, filterState.sortOption);
                    return ListView.builder(
                      padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
                      itemCount: 1 + (displayData.isEmpty ? 1 : sections.length),
                      itemBuilder: (context, index) {
                        if (index == 0) {
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 14),
                            child: _PeriodSummaryCard(
                              items: displayData,
                              filter: filterState,
                              onChanged: filterNotifier.updateState,
                            ),
                          );
                        }
                        if (displayData.isEmpty) {
                          return AppCard(
                            child: AppEmptyState(
                              icon: FluentIcons.search_info_24_regular,
                              title: searching ? 'Nothing matches' : 'No transactions here',
                              message: searching
                                  ? 'Try another search, type or period.'
                                  : 'Nothing was recorded in this period.',
                              actionLabel: searching ? 'Clear filters' : null,
                              onAction: searching ? filterNotifier.reset : null,
                            ),
                          );
                        }
                        final section = sections[index - 1];
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 14),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              if (section.label != null)
                                Padding(
                                  padding: const EdgeInsets.fromLTRB(4, 0, 4, 8),
                                  child: Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          section.label!,
                                          style: TextStyle(color: colors.textSecondary, fontSize: 13, fontWeight: FontWeight.w700),
                                        ),
                                      ),
                                      if (section.net != 0)
                                        MoneyText(
                                          section.net.abs(),
                                          sign: section.net > 0 ? '+' : '-',
                                          style: TextStyle(color: colors.textSecondary, fontSize: 13, fontWeight: FontWeight.w700),
                                        ),
                                    ],
                                  ),
                                ),
                              AppListGroup(
                                children: [
                                  for (final data in section.items)
                                    TransactionCard(
                                      data: data,
                                      grouped: true,
                                      showDate: section.label == null,
                                      isPrivacyMode: isPrivate,
                                      onTap: () => context.push('/transactions/${data.id}'),
                                    ),
                                ],
                              ),
                            ],
                          ),
                        );
                      },
                    );
                  },
                  loading: () => const Padding(padding: EdgeInsets.all(20), child: SkeletonList(rows: 6)),
                  error: (err, stack) => Center(child: Text('Could not show transactions: $err')),
                );
              },
              loading: () => const Padding(padding: EdgeInsets.all(20), child: SkeletonList(rows: 6)),
              error: (err, _) => const Center(child: Text('Could not load transactions')),
            ),
          ),
        ],
      ),
    );
  }

  /// Rows under one header per day when sorted by date; one plain group
  /// otherwise (amount or title order would scatter the days).
  List<_DaySection> _groupByDay(List<TransactionDisplayData> items, TransactionSortOption sort) {
    final byDate = sort == TransactionSortOption.dateNewest || sort == TransactionSortOption.dateOldest;
    if (!byDate || items.isEmpty) return [if (items.isNotEmpty) _DaySection(null, items)];
    final sections = <_DaySection>[];
    DateTime? currentDay;
    for (final item in items) {
      final d = item.date;
      final day = d == null ? null : DateTime(d.year, d.month, d.day);
      if (sections.isEmpty || day != currentDay) {
        currentDay = day;
        sections.add(_DaySection(day == null ? item.dateText : _dayLabel(day), []));
      }
      sections.last.items.add(item);
    }
    return sections;
  }

  String _dayLabel(DateTime day) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    if (day == today) return 'Today';
    if (day == today.subtract(const Duration(days: 1))) return 'Yesterday';
    return DateFormat(day.year == now.year ? 'EEE, d MMM' : 'EEE, d MMM yyyy').format(day);
  }

  /// Filters set on the Filters page (the chips and the period card handle
  /// type and date).
  bool _hasAdvancedFilters(TransactionFilterState state) {
    return state.businessOnly ||
        state.excludeTransfers ||
        state.moneyActions.isNotEmpty ||
        state.accountId != null ||
        state.categoryId != null ||
        state.lifeArea != null ||
        state.needWantType != null ||
        state.spendingNature != null ||
        state.projectId != null ||
        state.clientId != null ||
        state.linkedContextFilters.isNotEmpty ||
        state.minAmount != null ||
        state.maxAmount != null ||
        state.sortOption != TransactionSortOption.dateNewest;
  }

  bool _hasActiveFilters(TransactionFilterState state) {
    return state.type != null ||
           state.dateRange != TransactionDateRange.allTime ||
           _hasAdvancedFilters(state);
  }

  List<Widget> _buildActiveFilterChips(BuildContext context, TransactionFilterState state, TransactionFilterNotifier notifier) {
    final List<Widget> chips = [];

    if (state.businessOnly) {
      chips.add(_buildChip(context, 'Business only', () => notifier.updateState(state.copyWith(businessOnly: false))));
    }
    if (state.excludeTransfers) {
      chips.add(_buildChip(context, 'No transfers', () => notifier.updateState(state.copyWith(excludeTransfers: false))));
    }
    if (state.moneyActions.isNotEmpty) {
      chips.add(_buildChip(context, state.moneyActions.length == 1 ? '1 action' : '${state.moneyActions.length} actions',
          () => notifier.updateState(state.copyWith(moneyActions: {}))));
    }
    if (state.needWantType != null) {
      chips.add(_buildChip(context, NeedWantType.labels[normalizeNeedWant(state.needWantType)] ?? state.needWantType!, () => notifier.updateState(state.copyWith(needWantType: ''))));
    }
    if (state.spendingNature != null) {
      chips.add(_buildChip(context, SpendingNature.labels[normalizeSpendingNature(state.spendingNature)] ?? state.spendingNature!, () => notifier.updateState(state.copyWith(spendingNature: ''))));
    }
    if (state.projectId != null) {
      chips.add(_buildChip(context, 'Project', () => notifier.updateState(state.copyWith(projectId: ''))));
    }
    if (state.clientId != null) {
      chips.add(_buildChip(context, 'Client', () => notifier.updateState(state.copyWith(clientId: ''))));
    }
    if (state.sortOption != TransactionSortOption.dateNewest) {
      chips.add(_buildChip(context, 'Sorted', () => notifier.updateState(state.copyWith(sortOption: TransactionSortOption.dateNewest))));
    }

    return chips.map((c) => Padding(padding: const EdgeInsets.only(right: 8), child: c)).toList();
  }

  Widget _buildChip(BuildContext context, String label, VoidCallback onRemove) {
    final colors = context.appColors;
    return InputChip(
      label: Text(label),
      selected: true,
      showCheckmark: false,
      onPressed: () => context.push('/transactions/filters'),
      onDeleted: onRemove,
      deleteIcon: Icon(FluentIcons.dismiss_16_regular, size: 16, color: colors.primaryDark),
    );
  }
}

class _DaySection {
  final String? label;
  final List<TransactionDisplayData> items;
  _DaySection(this.label, this.items);

  double get net => items.fold<double>(0, (sum, t) => sum + (t.isIncome ? t.amount : (t.isExpense ? -t.amount : 0)));
}

/// "‹ December 2026 ›" with money in, money out and net for what is listed.
/// Tap the period to choose another (all time, this year, a custom range).
class _PeriodSummaryCard extends StatelessWidget {
  final List<TransactionDisplayData> items;
  final TransactionFilterState filter;
  final ValueChanged<TransactionFilterState> onChanged;

  const _PeriodSummaryCard({required this.items, required this.filter, required this.onChanged});

  /// The month shown, when the period is exactly one calendar month.
  DateTime? get _month {
    final now = DateTime.now();
    switch (filter.dateRange) {
      case TransactionDateRange.thisMonth:
        return DateTime(now.year, now.month);
      case TransactionDateRange.lastMonth:
        return DateTime(now.year, now.month - 1);
      case TransactionDateRange.custom:
        final s = filter.customStartDate;
        final e = filter.customEndDate;
        if (s == null || e == null || s.day != 1) return null;
        final last = DateTime(s.year, s.month + 1, 0);
        return (e.year == last.year && e.month == last.month && e.day == last.day) ? DateTime(s.year, s.month) : null;
      default:
        return null;
    }
  }

  String get _label {
    final month = _month;
    if (month != null) return DateFormat(month.year == DateTime.now().year ? 'MMMM' : 'MMMM yyyy').format(month);
    switch (filter.dateRange) {
      case TransactionDateRange.allTime:
        return 'All time';
      case TransactionDateRange.today:
        return 'Today';
      case TransactionDateRange.thisWeek:
        return 'This week';
      case TransactionDateRange.thisYear:
        return 'This year';
      case TransactionDateRange.custom:
        final f = DateFormat('d MMM');
        final s = filter.customStartDate;
        final e = filter.customEndDate;
        if (s != null && e != null) return '${f.format(s)} – ${f.format(e)}';
        return 'Custom';
      default:
        return 'This month';
    }
  }

  void _showMonth(DateTime month) {
    final now = DateTime.now();
    if (month.year == now.year && month.month == now.month) {
      onChanged(filter.copyWith(dateRange: TransactionDateRange.thisMonth));
    } else {
      onChanged(filter.copyWith(
        dateRange: TransactionDateRange.custom,
        customStartDate: DateTime(month.year, month.month, 1),
        customEndDate: DateTime(month.year, month.month + 1, 0),
      ));
    }
  }

  Future<void> _choosePeriod(BuildContext context) async {
    final choice = await SearchablePicker.show<String>(
      context: context,
      title: 'Show',
      initialValue: switch (filter.dateRange) {
        TransactionDateRange.allTime => 'all',
        TransactionDateRange.thisMonth => 'month',
        TransactionDateRange.lastMonth => 'last',
        TransactionDateRange.thisWeek => 'week',
        TransactionDateRange.thisYear => 'year',
        _ => null,
      },
      items: [
        SearchablePickerItem(value: 'all', label: 'All time', leading: const Icon(FluentIcons.history_24_regular)),
        SearchablePickerItem(value: 'week', label: 'This week', leading: const Icon(FluentIcons.calendar_week_numbers_24_regular)),
        SearchablePickerItem(value: 'month', label: 'This month', leading: const Icon(FluentIcons.calendar_month_24_regular)),
        SearchablePickerItem(value: 'last', label: 'Last month', leading: const Icon(FluentIcons.calendar_arrow_counterclockwise_24_regular)),
        SearchablePickerItem(value: 'year', label: 'This year', leading: const Icon(FluentIcons.calendar_ltr_24_regular)),
        SearchablePickerItem(value: 'custom', label: 'Pick dates…', leading: const Icon(FluentIcons.calendar_edit_24_regular)),
      ],
    );
    if (choice == null || !context.mounted) return;
    switch (choice) {
      case 'all':
        onChanged(filter.copyWith(dateRange: TransactionDateRange.allTime));
      case 'week':
        onChanged(filter.copyWith(dateRange: TransactionDateRange.thisWeek));
      case 'month':
        onChanged(filter.copyWith(dateRange: TransactionDateRange.thisMonth));
      case 'last':
        onChanged(filter.copyWith(dateRange: TransactionDateRange.lastMonth));
      case 'year':
        onChanged(filter.copyWith(dateRange: TransactionDateRange.thisYear));
      case 'custom':
        final now = DateTime.now();
        final range = await showDateRangePicker(
          context: context,
          firstDate: DateTime(2000),
          lastDate: DateTime(now.year + 1, 12, 31),
          initialDateRange: filter.customStartDate != null && filter.customEndDate != null
              ? DateTimeRange(start: filter.customStartDate!, end: filter.customEndDate!)
              : null,
        );
        if (range != null) {
          onChanged(filter.copyWith(dateRange: TransactionDateRange.custom, customStartDate: range.start, customEndDate: range.end));
        }
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final now = DateTime.now();
    final month = _month;
    final isAllTime = filter.dateRange == TransactionDateRange.allTime;
    final canGoBack = month != null || isAllTime;
    final canGoForward = month != null && (month.year < now.year || (month.year == now.year && month.month < now.month));

    double moneyIn = 0, moneyOut = 0;
    for (final t in items) {
      if (t.isIncome) moneyIn += t.amount;
      if (t.isExpense) moneyOut += t.amount;
    }
    final net = moneyIn - moneyOut;

    Widget stat(String label, Widget value, CrossAxisAlignment align) => Column(
          crossAxisAlignment: align,
          children: [
            Text(label, style: TextStyle(color: colors.textSecondary, fontSize: 12, fontWeight: FontWeight.w600)),
            const SizedBox(height: 3),
            value,
          ],
        );

    return AppCard(
      padding: const EdgeInsets.fromLTRB(6, 6, 6, 16),
      child: Column(
        children: [
          Row(
            children: [
              IconButton(
                tooltip: 'Earlier',
                onPressed: canGoBack ? () => _showMonth(month == null ? DateTime(now.year, now.month) : DateTime(month.year, month.month - 1)) : null,
                icon: const Icon(FluentIcons.chevron_left_24_regular),
              ),
              Expanded(
                child: InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: () => _choosePeriod(context),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Flexible(
                          child: Text(
                            _label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(color: colors.textPrimary, fontSize: 16, fontWeight: FontWeight.w800),
                          ),
                        ),
                        const SizedBox(width: 4),
                        Icon(FluentIcons.chevron_down_16_regular, size: 16, color: colors.textSecondary),
                      ],
                    ),
                  ),
                ),
              ),
              IconButton(
                tooltip: 'Later',
                onPressed: canGoForward ? () => _showMonth(DateTime(month.year, month.month + 1)) : null,
                icon: const Icon(FluentIcons.chevron_right_24_regular),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Row(
              children: [
                Expanded(
                  child: stat(
                    'Money in',
                    MoneyText(moneyIn, tone: MoneyTone.income, style: TextStyle(color: colors.income, fontSize: 16, fontWeight: FontWeight.w800)),
                    CrossAxisAlignment.start,
                  ),
                ),
                Expanded(
                  child: stat(
                    'Money out',
                    MoneyText(moneyOut, tone: MoneyTone.expense, style: TextStyle(color: colors.expense, fontSize: 16, fontWeight: FontWeight.w800)),
                    CrossAxisAlignment.center,
                  ),
                ),
                Expanded(
                  child: stat(
                    'Net',
                    MoneyText(
                      net.abs(),
                      sign: net < 0 ? '-' : (net > 0 ? '+' : null),
                      style: TextStyle(color: colors.textPrimary, fontSize: 16, fontWeight: FontWeight.w800),
                    ),
                    CrossAxisAlignment.end,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
