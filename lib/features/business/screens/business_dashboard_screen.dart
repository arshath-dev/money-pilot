import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_colors_extension.dart';
import '../../../core/widgets/amount_text.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../providers/business_analytics_provider.dart';
import '../providers/projects_provider.dart';
import '../providers/clients_provider.dart';

class BusinessDashboardScreen extends ConsumerWidget {
  const BusinessDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final analyticsAsync = ref.watch(businessAnalyticsProvider);
    final projectsAsync = ref.watch(projectsProvider);
    final clientsAsync = ref.watch(clientsProvider);
    final colors = context.appColors;

    return Scaffold(
      backgroundColor: colors.background,
      appBar: AppBar(
        backgroundColor: colors.surface,
        title: Text('Business Center', style: TextStyle(color: colors.textPrimary, fontWeight: FontWeight.bold)),
        iconTheme: IconThemeData(color: colors.textPrimary),
        actions: [
          IconButton(
            icon: Icon(Icons.settings_outlined, color: colors.textPrimary),
            onPressed: () => _showSettingsDialog(context, ref, colors),
          ),
        ],
      ),
      body: analyticsAsync.when(
        data: (analytics) {
          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildPnLCard(analytics, colors),
                const SizedBox(height: 24),
                _buildReceivablesCard(analytics, colors),
                const SizedBox(height: 24),
                _buildSectionHeader('Operations', colors),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(child: _buildOperationCard(context, 'Clients', Icons.business_center, clientsAsync.value?.length ?? 0, colors, '/clients')),
                    const SizedBox(width: 16),
                    Expanded(child: _buildOperationCard(context, 'Projects', Icons.work, projectsAsync.value?.length ?? 0, colors, '/projects')),
                  ],
                ),
                const SizedBox(height: 40),
              ],
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(child: Text('Error: $err', style: TextStyle(color: colors.expense))),
      ),
    );
  }

  Widget _buildPnLCard(BusinessAnalyticsData analytics, AppColorsExtension colors) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: colors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('MONTHLY P&L', style: TextStyle(color: colors.textSecondary, fontSize: 12, fontWeight: FontWeight.bold, letterSpacing: 1.2)),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Income', style: TextStyle(color: colors.textPrimary)),
              AmountText(amount: analytics.monthlyIncome, style: TextStyle(color: colors.income, fontWeight: FontWeight.w600)),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Expenses', style: TextStyle(color: colors.textPrimary)),
              AmountText(amount: analytics.monthlyExpense, style: TextStyle(color: colors.expense, fontWeight: FontWeight.w600)),
            ],
          ),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Divider(color: colors.border, height: 1),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Net Profit', style: TextStyle(color: colors.textPrimary, fontWeight: FontWeight.bold)),
              AmountText(amount: analytics.monthlyProfit, style: TextStyle(color: analytics.monthlyProfit >= 0 ? colors.income : colors.expense, fontWeight: FontWeight.bold)),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Tax Reserve (${analytics.taxReservePercent.toStringAsFixed(0)}%)', style: TextStyle(color: colors.textSecondary)),
              AmountText(amount: analytics.monthlyTaxReserve, style: const TextStyle(color: Colors.orange, fontWeight: FontWeight.w600)),
            ],
          ),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Divider(color: colors.border, height: 1),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Profit After Tax', style: TextStyle(color: colors.primary, fontWeight: FontWeight.bold, fontSize: 16)),
              AmountText(amount: analytics.monthlyProfitAfterTax, style: TextStyle(color: colors.primary, fontWeight: FontWeight.bold, fontSize: 16)),
            ],
          ),
        ],
      ),
    ).animate().fadeIn(duration: 500.ms).slideY(begin: 0.1, end: 0, curve: Curves.easeOutCubic);
  }

  Widget _buildReceivablesCard(BusinessAnalyticsData analytics, AppColorsExtension colors) {
    final aging = analytics.receivableAging;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: colors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('OUTSTANDING RECEIVABLES', style: TextStyle(color: colors.textSecondary, fontSize: 12, fontWeight: FontWeight.bold, letterSpacing: 1.2)),
          const SizedBox(height: 16),
          AmountText(amount: aging.totalOutstanding, style: TextStyle(color: colors.textPrimary, fontSize: 32, fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _buildReceivableSubCard('Overdue', aging.overdueAmount, colors.expense, colors),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildReceivableSubCard('Due This Week', aging.dueThisWeekAmount, Colors.orange, colors),
              ),
            ],
          ),
        ],
      ),
    ).animate().fadeIn(duration: 500.ms, delay: 100.ms).slideY(begin: 0.1, end: 0, curve: Curves.easeOutCubic);
  }

  Widget _buildReceivableSubCard(String title, double amount, Color amountColor, AppColorsExtension colors) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: colors.background,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: TextStyle(color: colors.textSecondary, fontSize: 12)),
          const SizedBox(height: 4),
          AmountText(amount: amount, style: TextStyle(color: amountColor, fontWeight: FontWeight.bold, fontSize: 16)),
        ],
      ),
    );
  }

  Widget _buildOperationCard(BuildContext context, String title, IconData icon, int count, AppColorsExtension colors, String route) {
    return InkWell(
      onTap: () => context.push(route),
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: colors.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: colors.primary, size: 28),
            const SizedBox(height: 12),
            Text(title, style: TextStyle(color: colors.textPrimary, fontWeight: FontWeight.bold, fontSize: 16)),
            const SizedBox(height: 4),
            Text('$count active', style: TextStyle(color: colors.textSecondary, fontSize: 13)),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title, AppColorsExtension colors) {
    return Text(
      title.toUpperCase(),
      style: TextStyle(color: colors.textSecondary, fontSize: 12, fontWeight: FontWeight.bold, letterSpacing: 1.2),
    );
  }

  void _showSettingsDialog(BuildContext context, WidgetRef ref, AppColorsExtension colors) {
    final currentTax = ref.read(businessSettingsProvider);
    double tempVal = currentTax;

    showDialog(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              backgroundColor: colors.surface,
              title: Text('Business Settings', style: TextStyle(color: colors.textPrimary)),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Estimated Tax Reserve (%)', style: TextStyle(color: colors.textPrimary)),
                  Slider(
                    value: tempVal,
                    min: 0,
                    max: 50,
                    divisions: 50,
                    activeColor: colors.primary,
                    label: '${tempVal.toStringAsFixed(0)}%',
                    onChanged: (v) => setState(() => tempVal = v),
                  ),
                  const SizedBox(height: 8),
                  Text('Estimated Tax Reserve is only a planning estimate. It is not tax advice.', style: TextStyle(color: colors.textSecondary, fontSize: 12, fontStyle: FontStyle.italic)),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: Text('Cancel', style: TextStyle(color: colors.textSecondary)),
                ),
                TextButton(
                  onPressed: () {
                    ref.read(businessSettingsProvider.notifier).setTaxReservePercent(tempVal);
                    Navigator.pop(ctx);
                  },
                  child: Text('Save', style: TextStyle(color: colors.primary)),
                ),
              ],
            );
          }
        );
      },
    );
  }
}
