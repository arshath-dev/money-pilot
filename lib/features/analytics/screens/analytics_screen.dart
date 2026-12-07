import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_colors_extension.dart';
import 'package:go_router/go_router.dart';
import 'package:fluentui_system_icons/fluentui_system_icons.dart';
import '../providers/analytics_provider.dart';
import '../../../core/widgets/app_ui.dart';
import '../../../core/widgets/money_text.dart';

/// Reports: money in and out for a period, where it went, and other totals.
class AnalyticsScreen extends ConsumerWidget {
  const AnalyticsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.appColors;
    final analyticsAsync = ref.watch(analyticsProvider);
    final currentRange = ref.watch(analyticsRangeProvider);

    return Scaffold(
      backgroundColor: colors.background,
      appBar: AppBar(
        title: const Text('Reports'),
        backgroundColor: colors.background,
        centerTitle: false,
        actions: [
          IconButton(
            tooltip: 'Cash flow timeline',
            icon: Icon(FluentIcons.timeline_24_regular, color: colors.primaryDark),
            onPressed: () => context.push('/cash-flow'),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
        children: [
          AppSegmented<AnalyticsRange>(
            segments: const [
              AppSegment(AnalyticsRange.thisWeek, 'Week'),
              AppSegment(AnalyticsRange.thisMonth, 'Month'),
              AppSegment(AnalyticsRange.thisYear, 'Year'),
              AppSegment(AnalyticsRange.allTime, 'All time'),
            ],
            selected: currentRange == AnalyticsRange.custom ? null : currentRange,
            onChanged: (range) => ref.read(analyticsRangeProvider.notifier).state = range,
          ),
          const SizedBox(height: 16),
          ...analyticsAsync.when(
            skipLoadingOnReload: true,
            data: (data) => _content(context, data),
            loading: () => const [SkeletonBox(height: 170, radius: 20), SizedBox(height: 16), SkeletonList(rows: 4)],
            error: (err, _) => [Center(child: Text('Could not load reports: $err'))],
          ),
        ],
      ),
    );
  }

  List<Widget> _content(BuildContext context, AnalyticsData data) {
    final colors = context.appColors;
    return [
      _SummaryCard(data: data),
      const SizedBox(height: 12),
      AppListGroup(
        children: [
          AppListRow(
            icon: FluentIcons.timeline_24_regular,
            iconColor: colors.transfer,
            title: 'Cash flow timeline',
            subtitle: 'Every transaction, day by day',
            showChevron: true,
            onTap: () => context.push('/cash-flow'),
          ),
        ],
      ),
      const SizedBox(height: 26),
      if (data.totalExpense <= 0) ...[
        // One message instead of four empty breakdowns.
        const SectionHeader(title: 'Where it went'),
        const AppCard(
          child: AppEmptyState(
            icon: FluentIcons.data_pie_24_regular,
            title: 'No spending in this period',
            message: 'Spending you record shows up here, by category, need or want, and life area.',
          ),
        ),
      ] else ...[
        const SectionHeader(title: 'Spending by category'),
        _Breakdown(map: data.categoryBreakdown, total: data.totalExpense),
        const SizedBox(height: 26),
        const SectionHeader(title: 'Need, want or waste'),
        _Breakdown(map: data.needWantWaste, total: data.totalExpense),
        const SizedBox(height: 26),
        const SectionHeader(title: 'Fixed, flexible or growth'),
        _Breakdown(map: data.fixedFlexibleGrowth, total: data.totalExpense),
        const SizedBox(height: 26),
        const SectionHeader(title: 'Spending by life area'),
        _Breakdown(map: data.lifeAreas, total: data.totalExpense),
      ],
      ..._extraMetrics(context, data),
    ];
  }

  List<Widget> _extraMetrics(BuildContext context, AnalyticsData data) {
    final colors = context.appColors;
    final rows = <Widget>[];

    Widget row(String title, double value, IconData icon, Color iconColor, {bool? isExpense}) {
      final Color valueColor = isExpense == true
          ? colors.expense
          : isExpense == false
              ? colors.income
              : (value >= 0 ? colors.income : colors.expense);
      return AppListRow(
        icon: icon,
        iconColor: iconColor,
        title: title,
        trailing: MoneyText(
          value.abs(),
          sign: isExpense == null ? (value < 0 ? '-' : '+') : null,
          tone: valueColor == colors.expense ? MoneyTone.expense : MoneyTone.income,
          style: TextStyle(color: valueColor, fontWeight: FontWeight.w800, fontSize: 15),
        ),
      );
    }

    if (data.businessProfit != 0) {
      rows.add(row('Business profit', data.businessProfit, FluentIcons.briefcase_24_regular, Colors.indigo));
    }
    if (data.tradingNetPnl != 0) {
      rows.add(row('Trading net P&L', data.tradingNetPnl, FluentIcons.data_line_24_regular, Colors.purple));
    }
    if (data.travelSpending > 0) {
      rows.add(row('Travel spending', data.travelSpending, FluentIcons.airplane_take_off_24_regular, colors.transfer, isExpense: true));
    }
    if (data.pendingReceivables > 0) {
      rows.add(row('Owed to you', data.pendingReceivables, FluentIcons.arrow_down_left_24_regular, colors.income, isExpense: false));
    }
    if (data.pendingPayables > 0) {
      rows.add(row('You owe', data.pendingPayables, FluentIcons.arrow_up_right_24_regular, colors.expense, isExpense: true));
    }
    if (rows.isEmpty) return const [];

    return [
      const SizedBox(height: 26),
      const SectionHeader(title: 'Other money'),
      AppListGroup(children: rows),
    ];
  }
}

/// Money in, money out, what was kept, and a bar of spent against earned.
class _SummaryCard extends StatelessWidget {
  final AnalyticsData data;
  const _SummaryCard({required this.data});

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final spentShare = data.totalIncome > 0 ? (data.totalExpense / data.totalIncome).clamp(0.0, 1.0) : (data.totalExpense > 0 ? 1.0 : 0.0);
    final label = TextStyle(color: colors.textSecondary, fontSize: 12, fontWeight: FontWeight.w600);

    return AppCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Money in', style: label),
                    const SizedBox(height: 3),
                    MoneyText(data.totalIncome,
                        tone: MoneyTone.income, style: TextStyle(color: colors.income, fontSize: 22, fontWeight: FontWeight.w800)),
                  ],
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text('Money out', style: label),
                    const SizedBox(height: 3),
                    MoneyText(data.totalExpense,
                        tone: MoneyTone.expense, style: TextStyle(color: colors.expense, fontSize: 22, fontWeight: FontWeight.w800)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: spentShare),
              duration: const Duration(milliseconds: 500),
              curve: Curves.easeOutCubic,
              builder: (context, value, _) => LinearProgressIndicator(
                value: value,
                minHeight: 8,
                backgroundColor: colors.income.withValues(alpha: 0.18),
                valueColor: AlwaysStoppedAnimation(colors.expense.withValues(alpha: 0.85)),
              ),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            data.totalIncome > 0 ? 'Spent ${(spentShare * 100).toStringAsFixed(0)}% of what came in' : 'No income in this period',
            style: TextStyle(color: colors.textSecondary, fontSize: 12),
          ),
          const SizedBox(height: 14),
          Divider(height: 1, color: colors.divider),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Saved', style: label),
                    const SizedBox(height: 3),
                    MoneyText(
                      data.saved.abs(),
                      sign: data.saved < 0 ? '-' : null,
                      style: TextStyle(color: colors.textPrimary, fontSize: 17, fontWeight: FontWeight.w800),
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text('Savings rate', style: label),
                  const SizedBox(height: 3),
                  Text(
                    '${data.savingsRate.toStringAsFixed(1)}%',
                    style: TextStyle(
                      color: data.savingsRate >= 0 ? colors.income : colors.expense,
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Shares of spending, biggest first, each with its own colour and bar.
class _Breakdown extends StatelessWidget {
  final Map<String, double> map;
  final double total;
  const _Breakdown({required this.map, required this.total});

  /// Tidies codes such as 'need' or 'FIXED'; names people typed keep
  /// their own capitals.
  static String _label(String key) {
    final k = key.trim().replaceAll('_', ' ');
    if (k.isEmpty) return 'Other';
    if (k != k.toLowerCase() && k != k.toUpperCase()) return k;
    return k[0].toUpperCase() + k.substring(1).toLowerCase();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    if (total == 0 || map.isEmpty || !map.values.any((v) => v > 0)) {
      return const AppCard(
        child: AppEmptyState(
          icon: FluentIcons.data_pie_24_regular,
          title: 'No spending in this period',
          message: 'Spending you record shows up here.',
        ),
      );
    }

    final palette = [
      colors.primary,
      colors.transfer,
      colors.pending,
      Colors.purple,
      Colors.teal,
      Colors.pink,
      Colors.indigo,
      Colors.brown,
      Colors.blueGrey,
    ];
    final entries = map.entries.where((e) => e.value > 0).toList()..sort((a, b) => b.value.compareTo(a.value));

    return AppCard(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
      child: Column(
        children: [
          for (var i = 0; i < entries.length; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 10,
                        height: 10,
                        decoration: BoxDecoration(color: palette[i % palette.length], borderRadius: BorderRadius.circular(3)),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          _label(entries[i].key),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(color: colors.textPrimary, fontWeight: FontWeight.w700, fontSize: 14),
                        ),
                      ),
                      Text(
                        '${(entries[i].value / total * 100).toStringAsFixed(0)}%',
                        style: TextStyle(color: colors.textSecondary, fontSize: 12, fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(width: 10),
                      MoneyText(
                        entries[i].value,
                        tone: MoneyTone.expense,
                        style: TextStyle(color: colors.textPrimary, fontWeight: FontWeight.w800, fontSize: 14),
                      ),
                    ],
                  ),
                  const SizedBox(height: 7),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(999),
                    child: LinearProgressIndicator(
                      value: (entries[i].value / total).clamp(0.0, 1.0),
                      minHeight: 6,
                      backgroundColor: mutedFill(context),
                      valueColor: AlwaysStoppedAnimation(palette[i % palette.length]),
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
