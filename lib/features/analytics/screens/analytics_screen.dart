import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_colors_extension.dart';
import '../../../core/utils/currency_formatter.dart';
import 'package:go_router/go_router.dart';
import 'package:fluentui_system_icons/fluentui_system_icons.dart';
import '../providers/analytics_provider.dart';

class AnalyticsScreen extends ConsumerWidget {
  const AnalyticsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final analyticsAsync = ref.watch(analyticsProvider);
    final currentRange = ref.watch(analyticsRangeProvider);

    return Scaffold(
      backgroundColor: context.appColors.background,
      appBar: AppBar(
        title: Text('Analytics', style: TextStyle(color: context.appColors.textPrimary, fontWeight: FontWeight.bold)),
        backgroundColor: context.appColors.background,
        elevation: 0,
        centerTitle: true,
        actions: [
          IconButton(
            icon: Icon(Icons.pie_chart, color: context.appColors.primary),
            onPressed: () {},
          ),
        ],
      ),
      body: analyticsAsync.when(
        skipLoadingOnReload: true,
        data: (data) {
          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildTimeFilters(context, ref, currentRange),
                const SizedBox(height: 24),
                
                _buildSummaryGrid(context, data),
                const SizedBox(height: 16),
                
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () => context.push('/cash-flow'),
                    icon: Icon(FluentIcons.list_24_regular, color: context.appColors.textPrimary),
                    label: Text('View Cash Flow Timeline', style: TextStyle(color: context.appColors.textPrimary, fontWeight: FontWeight.bold)),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: context.appColors.primary.withValues(alpha: 0.1),
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16), side: BorderSide(color: context.appColors.primary.withValues(alpha: 0.3))),
                    ),
                  ),
                ),
                
                const SizedBox(height: 32),
                
                Text('Category Spending', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
                const SizedBox(height: 16),
                _buildBreakdown(context, data.categoryBreakdown, data.totalExpense),
                
                const SizedBox(height: 32),
                Text('Need vs Want vs Waste', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
                const SizedBox(height: 16),
                _buildBreakdown(context, data.needWantWaste, data.totalExpense),
                
                const SizedBox(height: 32),
                Text('Fixed vs Flexible vs Growth', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
                const SizedBox(height: 16),
                _buildBreakdown(context, data.fixedFlexibleGrowth, data.totalExpense),
                
                const SizedBox(height: 32),
                Text('Life Area Spending', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
                const SizedBox(height: 16),
                _buildBreakdown(context, data.lifeAreas, data.totalExpense),
                
                const SizedBox(height: 32),
                _buildExtraMetrics(context, data),

                const SizedBox(height: 48),
              ],
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(child: Text('Error: $err')),
      ),
    );
  }

  Widget _buildTimeFilters(BuildContext context, WidgetRef ref, AnalyticsRange currentRange) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          _buildTimeChip(context, ref, 'This Week', AnalyticsRange.thisWeek, currentRange),
          const SizedBox(width: 8),
          _buildTimeChip(context, ref, 'This Month', AnalyticsRange.thisMonth, currentRange),
          const SizedBox(width: 8),
          _buildTimeChip(context, ref, 'This Year', AnalyticsRange.thisYear, currentRange),
          const SizedBox(width: 8),
          _buildTimeChip(context, ref, 'All Time', AnalyticsRange.allTime, currentRange),
        ],
      ),
    );
  }

  Widget _buildTimeChip(BuildContext context, WidgetRef ref, String label, AnalyticsRange range, AnalyticsRange currentRange) {
    final isSelected = range == currentRange;
    return GestureDetector(
      onTap: () {
        ref.read(analyticsRangeProvider.notifier).state = range;
      },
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
            color: isSelected ? Colors.white : context.appColors.textSecondary,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
            fontSize: 13,
          ),
        ),
      ),
    );
  }

  Widget _buildSummaryGrid(BuildContext context, AnalyticsData data) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(child: _buildSmallCard(context, 'Income', CurrencyFormatter.format(data.totalIncome), context.appColors.income)),
            const SizedBox(width: 16),
            Expanded(child: _buildSmallCard(context, 'Expense', CurrencyFormatter.format(data.totalExpense), context.appColors.expense)),
          ],
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(child: _buildSmallCard(context, 'Saved', CurrencyFormatter.format(data.saved), data.saved >= 0 ? context.appColors.income : context.appColors.expense)),
            const SizedBox(width: 16),
            Expanded(child: _buildSmallCard(context, 'Savings Rate', '${data.savingsRate.toStringAsFixed(1)}%', data.savingsRate >= 0 ? context.appColors.income : context.appColors.expense)),
          ],
        ),
      ],
    );
  }

  Widget _buildSmallCard(BuildContext context, String title, String value, Color valueColor) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: context.appColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: context.appColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: TextStyle(color: context.appColors.textSecondary, fontSize: 13)),
          const SizedBox(height: 12),
          Text(value, style: TextStyle(color: valueColor, fontWeight: FontWeight.bold, fontSize: 18)),
        ],
      ),
    );
  }

  Widget _buildBreakdown(BuildContext context, Map<String, double> map, double total) {
    if (total == 0 || map.isEmpty || !map.values.any((v) => v > 0)) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(32),
        decoration: BoxDecoration(
          color: context.appColors.surface,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: context.appColors.border),
        ),
        child: Column(
          children: [
            Icon(Icons.pie_chart_outline, size: 64, color: context.appColors.textDisabled.withValues(alpha: 0.3)),
            const SizedBox(height: 16),
            Text('No spending data for this period', style: TextStyle(color: context.appColors.textSecondary)),
          ],
        ),
      );
    }

    final entries = map.entries.where((e) => e.value > 0).toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: context.appColors.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: context.appColors.border),
      ),
      child: Column(
        children: entries.map((e) {
          final pct = (e.value / total);
          return Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Container(width: 12, height: 12, decoration: BoxDecoration(color: context.appColors.expense, shape: BoxShape.circle)),
                        const SizedBox(width: 8),
                        Text(e.key.toUpperCase(), style: TextStyle(color: context.appColors.textPrimary, fontWeight: FontWeight.w500)),
                      ],
                    ),
                    Text('${(pct * 100).toStringAsFixed(1)}%', style: TextStyle(color: context.appColors.textSecondary)),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: LinearProgressIndicator(
                        value: pct,
                        backgroundColor: context.appColors.border,
                        valueColor: AlwaysStoppedAnimation<Color>(context.appColors.primary),
                        minHeight: 8,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Text(CurrencyFormatter.format(e.value), style: TextStyle(color: context.appColors.textPrimary, fontWeight: FontWeight.bold, fontSize: 13)),
                  ],
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildExtraMetrics(BuildContext context, AnalyticsData data) {
    final List<Widget> cards = [];

    if (data.businessProfit != 0) {
      cards.add(_buildExtraMetricCard(context, 'Business Profit', data.businessProfit, Icons.business_center));
    }
    if (data.tradingNetPnl != 0) {
      cards.add(_buildExtraMetricCard(context, 'Trading Net P&L', data.tradingNetPnl, Icons.show_chart));
    }
    if (data.travelSpending > 0) {
      cards.add(_buildExtraMetricCard(context, 'Travel Spending', data.travelSpending, Icons.flight_takeoff, isExpense: true));
    }
    if (data.pendingReceivables > 0) {
      cards.add(_buildExtraMetricCard(context, 'Pending Receivables', data.pendingReceivables, Icons.arrow_downward, isExpense: false));
    }
    if (data.pendingPayables > 0) {
      cards.add(_buildExtraMetricCard(context, 'Pending Payables', data.pendingPayables, Icons.arrow_upward, isExpense: true));
    }

    if (cards.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Additional Metrics', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
        const SizedBox(height: 16),
        ...cards,
      ],
    );
  }

  Widget _buildExtraMetricCard(BuildContext context, String title, double value, IconData icon, {bool? isExpense}) {
    Color valueColor = context.appColors.textPrimary;
    if (isExpense == true) {
      valueColor = context.appColors.expense;
    } else if (isExpense == false) {
      valueColor = context.appColors.income;
    } else {
      valueColor = value >= 0 ? context.appColors.income : context.appColors.expense;
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: context.appColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: context.appColors.border),
      ),
      child: Row(
        children: [
          Icon(icon, color: context.appColors.primary),
          const SizedBox(width: 16),
          Expanded(child: Text(title, style: TextStyle(color: context.appColors.textSecondary, fontWeight: FontWeight.w500))),
          Text(CurrencyFormatter.format(value.abs()), style: TextStyle(color: valueColor, fontWeight: FontWeight.bold, fontSize: 16)),
        ],
      ),
    );
  }
}
