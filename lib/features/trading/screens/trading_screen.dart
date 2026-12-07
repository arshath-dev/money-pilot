import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fluentui_system_icons/fluentui_system_icons.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../core/theme/app_colors_extension.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../data/models/account_model.dart';
import '../providers/trading_provider.dart';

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
        title: Text('Trading', style: TextStyle(color: colors.textPrimary, fontSize: 18, fontWeight: FontWeight.w600)),
        centerTitle: true,
        backgroundColor: colors.background,
        elevation: 0,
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
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 16, 24, 8),
              child: Text(
                'Trading Accounts',
                style: TextStyle(color: colors.textPrimary, fontSize: 18, fontWeight: FontWeight.w600),
              ),
            ),
          ),

          // 5. Trading Accounts List
          _buildAccountsList(context, accountsAsync, colors),
          
          // 6. Trading Records Title
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 24, 24, 8),
              child: Text(
                'Trading Records',
                style: TextStyle(color: colors.textPrimary, fontSize: 18, fontWeight: FontWeight.w600),
              ),
            ),
          ),
          
          // 7. Trading Records List
          _buildTransactionsList(context, transactionsAsync, colors),
          
          const SliverToBoxAdapter(child: SizedBox(height: 80)), // Bottom padding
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
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
      child: Row(
        children: TradingTimeRange.values.map((range) {
          final isSelected = currentRange == range;
          String label = '';
          switch (range) {
            case TradingTimeRange.today: label = 'Today'; break;
            case TradingTimeRange.thisWeek: label = 'This Week'; break;
            case TradingTimeRange.thisMonth: label = 'This Month'; break;
            case TradingTimeRange.lastMonth: label = 'Last Month'; break;
            case TradingTimeRange.custom: label = 'Custom'; break;
            case TradingTimeRange.allTime: label = 'All Time'; break;
          }
          
          // If custom is selected, try to show the actual date string
          if (range == TradingTimeRange.custom && isSelected) {
            final customRange = ref.read(tradingCustomRangeProvider);
            if (customRange != null) {
              final DateFormat format = DateFormat('MMM d');
              label = '${format.format(customRange.start)} - ${format.format(customRange.end)}';
            }
          }

          return Padding(
            padding: const EdgeInsets.only(right: 8.0),
            child: ChoiceChip(
              label: Text(label, style: TextStyle(color: isSelected ? Colors.white : colors.textSecondary, fontWeight: isSelected ? FontWeight.bold : FontWeight.normal)),
              selected: isSelected,
              onSelected: (selected) async {
                if (selected) {
                  if (range == TradingTimeRange.custom) {
                    final custom = await showDateRangePicker(
                      context: context,
                      firstDate: DateTime(2000),
                      lastDate: DateTime(2100),
                      builder: (context, child) {
                        return Theme(
                          data: Theme.of(context).copyWith(
                            colorScheme: ColorScheme.dark(
                              primary: colors.primary,
                              onPrimary: context.appColors.textPrimary,
                              surface: colors.surface,
                              onSurface: colors.textPrimary,
                            ),
                          ),
                          child: child!,
                        );
                      },
                    );
                    if (custom != null) {
                      ref.read(tradingCustomRangeProvider.notifier).state = custom;
                      ref.read(tradingTimeRangeProvider.notifier).state = range;
                    }
                  } else {
                    ref.read(tradingTimeRangeProvider.notifier).state = range;
                  }
                }
              },
              backgroundColor: colors.surface,
              selectedColor: colors.primary,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20), side: BorderSide.none),
              showCheckmark: false,
            ),
          );
        }).toList(),
      ),
    );
  }
  
  Widget _buildActionFilters(BuildContext context, WidgetRef ref, TradingActionFilter currentFilter, dynamic colors) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
      child: Row(
        children: TradingActionFilter.values.map((filter) {
          final isSelected = currentFilter == filter;
          String label = filter.name[0].toUpperCase() + filter.name.substring(1);
          
          return Padding(
            padding: const EdgeInsets.only(right: 8.0),
            child: ChoiceChip(
              label: Text(label, style: TextStyle(color: isSelected ? Colors.white : colors.textSecondary, fontWeight: isSelected ? FontWeight.bold : FontWeight.normal)),
              selected: isSelected,
              onSelected: (selected) {
                if (selected) {
                  ref.read(tradingActionFilterProvider.notifier).state = filter;
                }
              },
              backgroundColor: colors.surface,
              selectedColor: colors.primary,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20), side: BorderSide.none),
              showCheckmark: false,
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildMetricsDashboard(BuildContext context, AsyncValue<double> capitalAsync, AsyncValue<TradingMetricsModel> metricsAsync, dynamic colors) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 8.0),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(child: _buildSimpleMetricCard(context, 'Trading Capital', capitalAsync, FluentIcons.wallet_24_regular, colors.primary, colors)),
              const SizedBox(width: 12),
              Expanded(
                child: metricsAsync.when(
                  skipLoadingOnReload: true,
                  data: (m) => _buildSimpleMetricCardStatic(context, 'Net P&L', m.netPnl, FluentIcons.arrow_trending_lines_24_regular, m.netPnl >= 0 ? colors.income : colors.expense, colors),
                  loading: () => _buildLoadingCard(colors),
                  error: (_, __) => _buildErrorCard(colors),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          metricsAsync.when(
            skipLoadingOnReload: true,
            data: (m) => Column(
              children: [
                Row(
                  children: [
                    Expanded(child: _buildSmallMetricCard(context, 'Deposited', m.totalDeposited, FluentIcons.arrow_download_24_regular, colors.primary, colors)),
                    const SizedBox(width: 12),
                    Expanded(child: _buildSmallMetricCard(context, 'Withdrawn', m.totalWithdrawn, FluentIcons.arrow_upload_24_regular, colors.expense, colors)),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(child: _buildSmallMetricCard(context, 'Profit', m.totalProfit, FluentIcons.arrow_up_24_regular, colors.income, colors)),
                    const SizedBox(width: 12),
                    Expanded(child: _buildSmallMetricCard(context, 'Loss', m.totalLoss, FluentIcons.arrow_down_24_regular, colors.expense, colors)),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(child: _buildSmallMetricCard(context, 'Charges', m.totalCharges, FluentIcons.receipt_24_regular, colors.textSecondary, colors)),
                    const SizedBox(width: 12),
                    Expanded(child: _buildReturnCard(context, m, colors)),
                  ],
                ),
              ],
            ),
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (_, __) => const Center(child: Text('Error loading metrics')),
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

  Widget _buildSimpleMetricCardStatic(BuildContext context, String title, double val, IconData icon, Color color, dynamic colors) {
    final prefix = val < 0 ? '-' : '';
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withValues(alpha: 0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 20, color: color),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(color: color, fontWeight: FontWeight.w600, fontSize: 13),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            '$prefix${CurrencyFormatter.format(val.abs())}',
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: color),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
  
  Widget _buildSmallMetricCard(BuildContext context, String title, double val, IconData icon, Color color, dynamic colors) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 16, color: color),
              const SizedBox(width: 6),
              Expanded(
                child: Text(title, style: TextStyle(color: colors.textSecondary, fontSize: 12), maxLines: 1, overflow: TextOverflow.ellipsis),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            CurrencyFormatter.format(val),
            style: TextStyle(color: colors.textPrimary, fontSize: 16, fontWeight: FontWeight.bold),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget _buildReturnCard(BuildContext context, TradingMetricsModel m, dynamic colors) {
    final val = m.periodReturnPercentage;
    final color = val >= 0 ? colors.income : colors.expense;
    final prefix = val > 0 ? '+' : '';
    
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(FluentIcons.data_trending_24_regular, size: 16, color: color),
              const SizedBox(width: 6),
              Expanded(
                child: Text(m.usedFallbackPeriodReturn ? 'Return (On Dep)' : 'Return %', style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.bold), maxLines: 1, overflow: TextOverflow.ellipsis),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            '$prefix${val.toStringAsFixed(2)}%',
            style: TextStyle(color: color, fontSize: 16, fontWeight: FontWeight.bold),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget _buildLoadingCard(dynamic colors) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: colors.surface, borderRadius: BorderRadius.circular(16)),
      height: 80,
      alignment: Alignment.center,
      child: const CircularProgressIndicator(),
    );
  }

  Widget _buildErrorCard(dynamic colors) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: colors.surface, borderRadius: BorderRadius.circular(16)),
      height: 80,
      alignment: Alignment.center,
      child: Text('Error', style: TextStyle(color: colors.expense)),
    );
  }

  Widget _buildAccountsList(BuildContext context, AsyncValue<List<AccountModel>> accountsAsync, dynamic colors) {
    return accountsAsync.when(
      skipLoadingOnReload: true,
      data: (accounts) {
        if (accounts.isEmpty) {
          return SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                children: [
                  Text(
                    'No trading accounts yet.',
                    style: TextStyle(color: colors.textSecondary),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    onPressed: () => context.push('/accounts/add?type=trading'),
                    icon: const Icon(FluentIcons.add_24_regular),
                    label: const Text('Add trading account'),
                  ),
                ],
              ),
            ),
          );
        }
        
        return SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0),
          sliver: SliverList(
            delegate: SliverChildBuilderDelegate(
              (context, index) {
                final account = accounts[index];
                return Card(
                  color: colors.surface,
                  margin: const EdgeInsets.only(bottom: 12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  clipBehavior: Clip.antiAlias,
                  child: ListTile(
                    onTap: () => context.push('/accounts/${account.id}'),
                    leading: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(color: colors.primary.withValues(alpha: 0.1), shape: BoxShape.circle),
                      child: Icon(FluentIcons.wallet_24_regular, color: colors.primary),
                    ),
                    title: Text(account.name, style: TextStyle(color: colors.textPrimary, fontWeight: FontWeight.w600), maxLines: 1, overflow: TextOverflow.ellipsis),
                    subtitle: Text(account.type.toUpperCase(), style: TextStyle(color: colors.textSecondary, fontSize: 12)),
                    trailing: Text(CurrencyFormatter.format(account.currentBalance), style: TextStyle(color: colors.textPrimary, fontWeight: FontWeight.bold, fontSize: 16)),
                  ),
                );
              },
              childCount: accounts.length,
            ),
          ),
        );
      },
      loading: () => const SliverToBoxAdapter(child: Center(child: CircularProgressIndicator())),
      error: (err, stack) => SliverToBoxAdapter(child: Center(child: Text('Error: $err'))),
    );
  }

  Widget _buildTransactionsList(BuildContext context, AsyncValue<List<dynamic>> transactionsAsync, dynamic colors) {
    return transactionsAsync.when(
      skipLoadingOnReload: true,
      data: (transactions) {
        if (transactions.isEmpty) {
          return SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Center(
                child: Text(
                  'No trading records found for this period.',
                  style: TextStyle(color: colors.textSecondary),
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          );
        }

        final dateFormat = DateFormat('MMM d, yyyy');

        return SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0),
          sliver: SliverList(
            delegate: SliverChildBuilderDelegate(
              (context, index) {
                final t = transactions[index];
                final actionStr = t.moneyAction.toLowerCase().replaceAll('_', '');
                
                IconData icon;
                Color color;
                String title;
                String sign = '';

                if (actionStr == 'tradingdeposit') {
                  icon = FluentIcons.arrow_download_24_regular;
                  color = colors.primary;
                  title = 'Trading Deposit';
                  sign = '+';
                } else if (actionStr == 'tradingwithdrawal') {
                  icon = FluentIcons.arrow_upload_24_regular;
                  color = colors.expense;
                  title = 'Trading Withdrawal';
                  sign = '-';
                } else if (actionStr == 'tradingprofit') {
                  icon = FluentIcons.arrow_up_24_regular;
                  color = colors.income;
                  title = 'Trading Profit';
                  sign = '+';
                } else if (actionStr == 'tradingloss') {
                  icon = FluentIcons.arrow_down_24_regular;
                  color = colors.expense;
                  title = 'Trading Loss';
                  sign = '-';
                } else if (actionStr == 'tradingcharges') {
                  icon = FluentIcons.receipt_24_regular;
                  color = colors.textSecondary;
                  title = 'Trading Charges';
                  sign = '-';
                } else {
                  icon = FluentIcons.money_24_regular;
                  color = colors.textPrimary;
                  title = 'Unknown';
                }

                return Card(
                  color: colors.surface,
                  margin: const EdgeInsets.only(bottom: 12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  clipBehavior: Clip.antiAlias,
                  child: ListTile(
                    onTap: () => context.push('/transactions/${t.id}'),
                    leading: Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(color: color.withValues(alpha: 0.1), shape: BoxShape.circle),
                      child: Icon(icon, color: color, size: 20),
                    ),
                    title: Text(title, style: TextStyle(color: colors.textPrimary, fontWeight: FontWeight.w600)),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(dateFormat.format(t.date), style: TextStyle(color: colors.textSecondary, fontSize: 12)),
                        if (t.note != null && t.note!.isNotEmpty) 
                          Text(t.note!, style: TextStyle(color: colors.textSecondary, fontSize: 12), maxLines: 1, overflow: TextOverflow.ellipsis),
                      ],
                    ),
                    trailing: Text(
                      '$sign${CurrencyFormatter.format(t.amount)}',
                      style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 16),
                    ),
                  ),
                );
              },
              childCount: transactions.length,
            ),
          ),
        );
      },
      loading: () => const SliverToBoxAdapter(child: Center(child: CircularProgressIndicator())),
      error: (err, stack) => SliverToBoxAdapter(child: Center(child: Text('Error: $err'))),
    );
  }
}
