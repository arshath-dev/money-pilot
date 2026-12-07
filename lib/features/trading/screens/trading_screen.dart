import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fluentui_system_icons/fluentui_system_icons.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../core/theme/app_colors_extension.dart';
import '../../../data/models/account_model.dart';
import '../providers/trading_provider.dart';
import '../../../core/widgets/app_ui.dart';
import '../../../core/widgets/money_text.dart';

class TradingScreen extends ConsumerWidget {
  const TradingScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.appColors;
    final accountsAsync = ref.watch(tradingAccountsProvider);
    // Capital is what the trading accounts hold right now.
    final capitalAsync = accountsAsync.whenData(
      (accounts) => accounts.fold<double>(0, (sum, a) => sum + a.currentBalance),
    );
    final metricsAsync = ref.watch(tradingMetricsProvider);
    final transactionsAsync = ref.watch(filteredTradingTransactionsProvider);
    
    final timeRange = ref.watch(tradingTimeRangeProvider);
    final actionFilter = ref.watch(tradingActionFilterProvider);

    return Scaffold(
      backgroundColor: colors.background,
      appBar: AppBar(
        title: const Text('Trading'),
        backgroundColor: colors.background,
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddRecordSheet(context, ref, accountsAsync.valueOrNull ?? const []),
        icon: const Icon(FluentIcons.add_24_regular),
        label: const Text('Add record'),
      ),
      body: CustomScrollView(
        slivers: [
          // 1. Time Filters
          SliverToBoxAdapter(
            child: _buildTimeFilters(context, ref, timeRange, colors),
          ),
          
          // 2. Metrics Section
          SliverToBoxAdapter(
            child: _buildMetricsDashboard(context, capitalAsync, metricsAsync, colors),
          ),
          
          // 3. Action Filters
          SliverToBoxAdapter(
            child: _buildActionFilters(context, ref, actionFilter, colors),
          ),
          
          // 4. Trading Accounts Title
          const SliverToBoxAdapter(
            child: SectionHeader(title: 'Trading accounts', padding: EdgeInsets.fromLTRB(20, 18, 20, 10)),
          ),

          // 5. Trading Accounts List
          _buildAccountsList(context, accountsAsync, colors),
          
          // 6. Trading Records Title
          const SliverToBoxAdapter(
            child: SectionHeader(title: 'Records', padding: EdgeInsets.fromLTRB(20, 24, 20, 10)),
          ),
          
          // 7. Trading Records List
          _buildTransactionsList(context, transactionsAsync, colors),
          
          const SliverToBoxAdapter(child: SizedBox(height: 96)), // Room for the add button
        ],
      ),
    );
  }
  
  /// Deposit, withdraw, profit, loss or charges: opens Add Transaction with
  /// the action chosen and, when there is one trading account, that account.
  void _showAddRecordSheet(BuildContext context, WidgetRef ref, List<AccountModel> accounts) {
    final colors = context.appColors;
    if (accounts.isEmpty) {
      showDialog<void>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: const Text('No trading account yet'),
          content: const Text('Add a trading account first, then record deposits, withdrawals, profit, loss and charges.'),
          actions: [
            TextButton(onPressed: () => Navigator.pop(dialogContext), child: const Text('Cancel')),
            FilledButton(
              onPressed: () {
                Navigator.pop(dialogContext);
                context.push('/accounts/add?type=trading');
              },
              child: const Text('Add trading account'),
            ),
          ],
        ),
      );
      return;
    }

    // The account the screen is filtered to, else the only one there is.
    final filtered = ref.read(tradingAccountFilterProvider);
    final String? tradingId = filtered ?? (accounts.length == 1 ? accounts.first.id : null);

    String route(String action) {
      final params = <String, String>{'moneyAction': action};
      if (tradingId != null) {
        // A deposit moves money *into* the trading account.
        params[action == 'trading_deposit' ? 'toAccountId' : 'accountId'] = tradingId;
      }
      return Uri(path: '/add-transaction', queryParameters: params).toString();
    }

    const actions = [
      ('trading_deposit', 'Deposit', 'Move money from a bank into trading', FluentIcons.arrow_download_24_regular),
      ('trading_withdrawal', 'Withdraw', 'Move money from trading to a bank', FluentIcons.arrow_upload_24_regular),
      ('trading_profit', 'Profit', 'A profit booked in the trading account', FluentIcons.arrow_up_24_regular),
      ('trading_loss', 'Loss', 'A loss booked in the trading account', FluentIcons.arrow_down_24_regular),
      ('trading_charges', 'Charges', 'Brokerage, taxes and other fees', FluentIcons.receipt_24_regular),
    ];

    showModalBottomSheet<void>(
      context: context,
      backgroundColor: colors.surface,
      showDragHandle: true,
      builder: (sheetContext) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final (id, title, subtitle, icon) in actions)
              ListTile(
                leading: Icon(icon, color: colors.primary),
                title: Text(title, style: TextStyle(color: colors.textPrimary, fontWeight: FontWeight.w600)),
                subtitle: Text(subtitle, style: TextStyle(color: colors.textSecondary, fontSize: 12)),
                onTap: () {
                  Navigator.pop(sheetContext);
                  context.push(route(id));
                },
              ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  Widget _buildTimeFilters(BuildContext context, WidgetRef ref, TradingTimeRange currentRange, dynamic colors) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
      child: Row(
        children: TradingTimeRange.values.map((range) {
          final isSelected = currentRange == range;
          String label = switch (range) {
            TradingTimeRange.today => 'Today',
            TradingTimeRange.thisWeek => 'This week',
            TradingTimeRange.thisMonth => 'This month',
            TradingTimeRange.lastMonth => 'Last month',
            TradingTimeRange.custom => 'Pick dates',
            TradingTimeRange.allTime => 'All time',
          };

          // When custom is chosen, show its dates.
          if (range == TradingTimeRange.custom && isSelected) {
            final customRange = ref.read(tradingCustomRangeProvider);
            if (customRange != null) {
              final DateFormat format = DateFormat('d MMM');
              label = '${format.format(customRange.start)} – ${format.format(customRange.end)}';
            }
          }

          return Padding(
            padding: const EdgeInsets.only(right: 8.0),
            child: ChoiceChip(
              label: Text(label),
              selected: isSelected,
              showCheckmark: false,
              onSelected: (selected) async {
                if (range == TradingTimeRange.custom) {
                  final custom = await showDateRangePicker(
                    context: context,
                    firstDate: DateTime(2000),
                    lastDate: DateTime(2100),
                    initialDateRange: ref.read(tradingCustomRangeProvider),
                  );
                  if (custom != null) {
                    ref.read(tradingCustomRangeProvider.notifier).state = custom;
                    ref.read(tradingTimeRangeProvider.notifier).state = range;
                  }
                } else if (selected) {
                  ref.read(tradingTimeRangeProvider.notifier).state = range;
                }
              },
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildActionFilters(BuildContext context, WidgetRef ref, TradingActionFilter currentFilter, dynamic colors) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
      child: Row(
        children: TradingActionFilter.values.map((filter) {
          final label = filter.name[0].toUpperCase() + filter.name.substring(1);
          return Padding(
            padding: const EdgeInsets.only(right: 8.0),
            child: ChoiceChip(
              label: Text(label),
              selected: currentFilter == filter,
              showCheckmark: false,
              onSelected: (selected) {
                if (selected) {
                  ref.read(tradingActionFilterProvider.notifier).state = filter;
                }
              },
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildMetricsDashboard(BuildContext context, AsyncValue<double> capitalAsync, AsyncValue<TradingMetricsModel> metricsAsync, dynamic colors) {
    final AppColorsExtension c = colors;
    Widget pair(Widget a, Widget b) => Row(children: [Expanded(child: a), const SizedBox(width: 10), Expanded(child: b)]);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        children: [
          pair(
            _buildSimpleMetricCard(context, 'Trading capital', capitalAsync, FluentIcons.wallet_24_regular, c.primary, colors),
            metricsAsync.when(
              skipLoadingOnReload: true,
              data: (m) => _buildSimpleMetricCardStatic(context, 'Net P&L', m.netPnl, FluentIcons.arrow_trending_lines_24_regular,
                  m.netPnl >= 0 ? c.income : c.expense, colors),
              loading: () => _buildLoadingCard(colors),
              error: (_, __) => _buildErrorCard(colors),
            ),
          ),
          const SizedBox(height: 10),
          metricsAsync.when(
            skipLoadingOnReload: true,
            data: (m) => Column(
              children: [
                pair(
                  _buildSmallMetricCard(context, 'Deposited', m.totalDeposited, FluentIcons.arrow_download_24_regular, c.primary, colors),
                  _buildSmallMetricCard(context, 'Withdrawn', m.totalWithdrawn, FluentIcons.arrow_upload_24_regular, c.expense, colors),
                ),
                const SizedBox(height: 10),
                pair(
                  _buildSmallMetricCard(context, 'Profit', m.totalProfit, FluentIcons.arrow_up_right_24_regular, c.income, colors),
                  _buildSmallMetricCard(context, 'Loss', m.totalLoss, FluentIcons.arrow_down_right_24_regular, c.expense, colors),
                ),
                const SizedBox(height: 10),
                pair(
                  _buildSmallMetricCard(context, 'Charges', m.totalCharges, FluentIcons.receipt_24_regular, Colors.blueGrey, colors),
                  _buildReturnCard(context, m, colors),
                ),
              ],
            ),
            loading: () => const SkeletonList(rows: 3),
            error: (_, __) => const Center(child: Text('Could not load trading figures')),
          ),
        ],
      ),
    );
  }

  Widget _buildSimpleMetricCard(BuildContext context, String title, AsyncValue<double> valueAsync, IconData icon, Color color, dynamic colors) {
    return valueAsync.when(
      skipLoadingOnReload: true,
      data: (val) => _buildSimpleMetricCardStatic(context, title, val, icon, color, colors),
      loading: () => _buildLoadingCard(colors),
      error: (_, __) => _buildErrorCard(colors),
    );
  }

  /// One of the two headline figures: a tinted card with a larger amount.
  Widget _buildSimpleMetricCardStatic(BuildContext context, String title, double val, IconData icon, Color color, dynamic colors) {
    final AppColorsExtension c = colors;
    final prefix = val < 0 ? '-' : '';
    return AppCard(
      padding: const EdgeInsets.all(14),
      radius: 18,
      color: Color.alphaBlend(color.withValues(alpha: 0.07), c.surface),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              IconTile(icon: icon, color: color, size: 32, iconSize: 17),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(color: c.textSecondary, fontWeight: FontWeight.w700, fontSize: 12.5),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          MoneyText(
            val.abs(),
            sign: prefix,
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: color),
          ),
        ],
      ),
    );
  }

  Widget _buildSmallMetricCard(BuildContext context, String title, double val, IconData icon, Color color, dynamic colors) {
    final AppColorsExtension c = colors;
    return AppCard(
      padding: const EdgeInsets.all(12),
      radius: 16,
      child: Row(
        children: [
          IconTile(icon: icon, color: color, size: 34, iconSize: 17),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: TextStyle(color: c.textSecondary, fontSize: 12, fontWeight: FontWeight.w600),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis),
                const SizedBox(height: 2),
                MoneyText(val, style: TextStyle(color: c.textPrimary, fontSize: 15, fontWeight: FontWeight.w800)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildReturnCard(BuildContext context, TradingMetricsModel m, dynamic colors) {
    final AppColorsExtension c = colors;
    final val = m.periodReturnPercentage;
    final color = val >= 0 ? c.income : c.expense;
    final prefix = val > 0 ? '+' : '';

    return AppCard(
      padding: const EdgeInsets.all(12),
      radius: 16,
      child: Row(
        children: [
          IconTile(icon: FluentIcons.data_trending_24_regular, color: color, size: 34, iconSize: 17),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(m.usedFallbackPeriodReturn ? 'Return on deposits' : 'Return',
                    style: TextStyle(color: c.textSecondary, fontSize: 12, fontWeight: FontWeight.w600),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis),
                const SizedBox(height: 2),
                Text(
                  '$prefix${val.toStringAsFixed(2)}%',
                  style: TextStyle(color: color, fontSize: 15, fontWeight: FontWeight.w800, fontFeatures: const [FontFeature.tabularFigures()]),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLoadingCard(dynamic colors) => const SkeletonBox(height: 92, radius: 18);

  Widget _buildErrorCard(dynamic colors) {
    final AppColorsExtension c = colors;
    return AppCard(
      radius: 18,
      child: SizedBox(height: 60, child: Center(child: Text('Could not load', style: TextStyle(color: c.expense)))),
    );
  }

  Widget _buildAccountsList(BuildContext context, AsyncValue<List<AccountModel>> accountsAsync, dynamic colors) {
    final AppColorsExtension c = colors;
    return accountsAsync.when(
      skipLoadingOnReload: true,
      data: (accounts) {
        if (accounts.isEmpty) {
          return SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            sliver: SliverToBoxAdapter(
              child: AppCard(
                child: AppEmptyState(
                  icon: FluentIcons.data_line_24_regular,
                  title: 'No trading account yet',
                  message: 'Add one to track deposits, profit, loss and charges.',
                  actionLabel: 'Add trading account',
                  onAction: () => context.push('/accounts/add?type=trading'),
                ),
              ),
            ),
          );
        }

        return SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          sliver: SliverToBoxAdapter(
            child: AppListGroup(
              children: [
                for (final account in accounts)
                  AppListRow(
                    icon: FluentIcons.data_line_24_regular,
                    iconColor: Color(account.color),
                    title: account.name,
                    subtitle: 'Trading account',
                    trailing: MoneyText(account.currentBalance, style: TextStyle(color: c.textPrimary, fontWeight: FontWeight.w800, fontSize: 15)),
                    onTap: () => context.push('/accounts/${account.id}'),
                  ),
              ],
            ),
          ),
        );
      },
      loading: () => const SliverPadding(padding: EdgeInsets.symmetric(horizontal: 20), sliver: SliverToBoxAdapter(child: SkeletonList(rows: 1))),
      error: (err, stack) => SliverToBoxAdapter(child: Center(child: Text('Could not load accounts: $err'))),
    );
  }

  Widget _buildTransactionsList(BuildContext context, AsyncValue<List<dynamic>> transactionsAsync, dynamic colors) {
    final AppColorsExtension c = colors;
    return transactionsAsync.when(
      skipLoadingOnReload: true,
      data: (transactions) {
        if (transactions.isEmpty) {
          return const SliverPadding(
            padding: EdgeInsets.symmetric(horizontal: 20),
            sliver: SliverToBoxAdapter(
              child: AppCard(
                child: AppEmptyState(
                  icon: FluentIcons.receipt_24_regular,
                  title: 'No records in this period',
                  message: 'Try another period, or add a record with the button below.',
                ),
              ),
            ),
          );
        }

        final dateFormat = DateFormat('d MMM yyyy');

        Widget row(dynamic t) {
          final actionStr = t.moneyAction.toLowerCase().replaceAll('_', '');
          final (IconData icon, Color color, String title, String sign) = switch (actionStr) {
            'tradingdeposit' => (FluentIcons.arrow_download_24_regular, c.primary, 'Deposit', '+'),
            'tradingwithdrawal' => (FluentIcons.arrow_upload_24_regular, c.expense, 'Withdrawal', '-'),
            'tradingprofit' => (FluentIcons.arrow_up_right_24_regular, c.income, 'Profit', '+'),
            'tradingloss' => (FluentIcons.arrow_down_right_24_regular, c.expense, 'Loss', '-'),
            'tradingcharges' => (FluentIcons.receipt_24_regular, Colors.blueGrey, 'Charges', '-'),
            _ => (FluentIcons.money_24_regular, c.textSecondary, 'Other', ''),
          };
          final note = (t.note as String?)?.trim() ?? '';
          return AppListRow(
            icon: icon,
            iconColor: color,
            title: title,
            subtitle: note.isEmpty ? dateFormat.format(t.date) : '${dateFormat.format(t.date)} · $note',
            trailing: MoneyText(
              t.amount,
              sign: sign,
              tone: sign == '-' ? MoneyTone.expense : MoneyTone.income,
              style: TextStyle(color: color == Colors.blueGrey ? c.textPrimary : color, fontWeight: FontWeight.w800, fontSize: 15),
            ),
            onTap: () => context.push('/transactions/${t.id}'),
          );
        }

        return SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          sliver: SliverToBoxAdapter(
            child: AppListGroup(children: [for (final t in transactions) row(t)]),
          ),
        );
      },
      loading: () => const SliverPadding(padding: EdgeInsets.symmetric(horizontal: 20), sliver: SliverToBoxAdapter(child: SkeletonList(rows: 3))),
      error: (err, stack) => SliverToBoxAdapter(child: Center(child: Text('Could not load records: $err'))),
    );
  }
}
