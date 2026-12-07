import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_colors_extension.dart';
import '../../../core/widgets/amount_text.dart';
import '../providers/forecast_provider.dart';

class ForecastScreen extends ConsumerWidget {
  const ForecastScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final forecastAsync = ref.watch(forecastProvider);
    final colors = context.appColors;

    return Scaffold(
      backgroundColor: colors.background,
      appBar: AppBar(
        title: Text('Month-End Forecast', style: TextStyle(color: colors.textPrimary, fontWeight: FontWeight.bold)),
        backgroundColor: colors.surface,
        iconTheme: IconThemeData(color: colors.textPrimary),
      ),
      body: forecastAsync.when(
        skipLoadingOnReload: true,
        data: (forecast) => _buildBody(context, forecast, colors),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(child: Text('Error: $err', style: TextStyle(color: colors.expense))),
      ),
    );
  }

  Widget _buildBody(BuildContext context, ForecastData forecast, AppColorsExtension colors) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildHeroCard(context, forecast, colors),
          const SizedBox(height: 24),
          _buildRiskCard(context, forecast, colors),
          const SizedBox(height: 24),
          _buildBreakdownSection(context, forecast, colors),
          const SizedBox(height: 24),
          _buildMetricsSection(context, forecast, colors),
          const SizedBox(height: 40),
        ],
      ),
    );
  }

  Widget _buildHeroCard(BuildContext context, ForecastData forecast, AppColorsExtension colors) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: colors.border),
      ),
      child: Column(
        children: [
          Text(
            'Predicted Month-End Balance',
            style: TextStyle(color: colors.textSecondary, fontSize: 14, fontWeight: FontWeight.w600, letterSpacing: 1.1),
          ),
          const SizedBox(height: 12),
          AmountText(
            amount: forecast.predictedMonthEndBalance,
            style: TextStyle(
              color: forecast.predictedMonthEndBalance >= 0 ? colors.income : colors.expense,
              fontSize: 36,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Based on your current balance, upcoming obligations, and projected spending.',
            textAlign: TextAlign.center,
            style: TextStyle(color: colors.textSecondary, fontSize: 12),
          ),
        ],
      ),
    );
  }

  Widget _buildRiskCard(BuildContext context, ForecastData forecast, AppColorsExtension colors) {
    Color riskColor;
    IconData riskIcon;
    String riskTitle;

    switch (forecast.riskLevel) {
      case ForecastRiskLevel.safe:
        riskColor = colors.income;
        riskIcon = Icons.check_circle_outline;
        riskTitle = 'Safe';
        break;
      case ForecastRiskLevel.watch:
        riskColor = Colors.orange;
        riskIcon = Icons.warning_amber_rounded;
        riskTitle = 'Watch';
        break;
      case ForecastRiskLevel.danger:
        riskColor = colors.expense;
        riskIcon = Icons.error_outline;
        riskTitle = 'Danger';
        break;
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: riskColor.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: riskColor.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          Icon(riskIcon, color: riskColor, size: 32),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Risk Level: $riskTitle', style: TextStyle(color: riskColor, fontWeight: FontWeight.bold, fontSize: 16)),
                const SizedBox(height: 4),
                Text(forecast.riskMessage, style: TextStyle(color: colors.textPrimary, fontSize: 14)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBreakdownSection(BuildContext context, ForecastData forecast, AppColorsExtension colors) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 8, bottom: 8),
          child: Text(
            'FORECAST BREAKDOWN',
            style: TextStyle(color: colors.textSecondary, fontSize: 12, fontWeight: FontWeight.bold, letterSpacing: 1.2),
          ),
        ),
        Container(
          decoration: BoxDecoration(
            color: colors.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: colors.border),
          ),
          child: Column(
            children: [
              _buildBreakdownRow(context, 'Current Available', forecast.currentAvailableBalance, colors.textPrimary, colors, Icons.account_balance_wallet_outlined),
              Divider(height: 1, color: colors.border),
              _buildBreakdownRow(context, 'Expected Income', forecast.expectedIncome, colors.income, colors, Icons.arrow_downward, isPositive: true),
              Divider(height: 1, color: colors.border),
              _buildBreakdownRow(context, 'Upcoming Bills', forecast.upcomingBills, colors.expense, colors, Icons.receipt_long_outlined, isNegative: true),
              Divider(height: 1, color: colors.border),
              _buildBreakdownRow(context, 'Upcoming Subscriptions', forecast.upcomingSubscriptions, colors.expense, colors, Icons.autorenew, isNegative: true),
              Divider(height: 1, color: colors.border),
              _buildBreakdownRow(context, 'Pending Payables', forecast.pendingPayables, colors.expense, colors, Icons.payment, isNegative: true),
              Divider(height: 1, color: colors.border),
              _buildBreakdownRow(context, 'Projected Flex Spend', forecast.projectedFlexibleSpending, colors.expense, colors, Icons.trending_up, isNegative: true),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildBreakdownRow(BuildContext context, String title, double amount, Color amountColor, AppColorsExtension colors, IconData icon, {bool isPositive = false, bool isNegative = false}) {
    String prefix = '';
    if (isPositive && amount > 0) prefix = '+';
    if (isNegative && amount > 0) prefix = '-';

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      child: Row(
        children: [
          Icon(icon, color: colors.textSecondary, size: 20),
          const SizedBox(width: 12),
          Expanded(child: Text(title, style: TextStyle(color: colors.textPrimary, fontSize: 15))),
          Row(
            children: [
              if (prefix.isNotEmpty) Text(prefix, style: TextStyle(color: amountColor, fontWeight: FontWeight.bold)),
              AmountText(amount: amount, style: TextStyle(color: amountColor, fontWeight: FontWeight.bold, fontSize: 15)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMetricsSection(BuildContext context, ForecastData forecast, AppColorsExtension colors) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 8, bottom: 8),
          child: Text(
            'PREDICTED METRICS',
            style: TextStyle(color: colors.textSecondary, fontSize: 12, fontWeight: FontWeight.bold, letterSpacing: 1.2),
          ),
        ),
        Row(
          children: [
            Expanded(
              child: _buildMetricCard(
                'Predicted Savings',
                forecast.predictedSavings,
                forecast.predictedSavings >= 0 ? colors.income : colors.expense,
                colors,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: _buildMetricCard(
                'Savings Rate',
                forecast.predictedSavingsRate,
                forecast.predictedSavingsRate >= 20 ? colors.income : (forecast.predictedSavingsRate >= 0 ? Colors.orange : colors.expense),
                colors,
                isPercentage: true,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        _buildMetricCard(
          'Daily Safe Spend Forecast',
          forecast.dailySafeSpendForecast,
          colors.primary,
          colors,
        ),
      ],
    );
  }

  Widget _buildMetricCard(String title, double value, Color valueColor, AppColorsExtension colors, {bool isPercentage = false}) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: colors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: TextStyle(color: colors.textSecondary, fontSize: 13, fontWeight: FontWeight.w500)),
          const SizedBox(height: 8),
          if (isPercentage)
            Text('${value.toStringAsFixed(1)}%', style: TextStyle(color: valueColor, fontSize: 20, fontWeight: FontWeight.bold))
          else
            AmountText(amount: value, style: TextStyle(color: valueColor, fontSize: 20, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}
