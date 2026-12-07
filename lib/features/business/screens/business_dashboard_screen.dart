import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_colors_extension.dart';
import '../../../core/utils/navigation_utils.dart';
import '../../../core/widgets/amount_text.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:fluentui_system_icons/fluentui_system_icons.dart';

import '../providers/business_analytics_provider.dart';
import '../providers/projects_provider.dart';
import '../providers/business_agenda_provider.dart';

class BusinessDashboardScreen extends ConsumerWidget {
  const BusinessDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final analyticsAsync = ref.watch(businessAnalyticsProvider);
    final agendaAsync = ref.watch(businessAgendaProvider);
    final projectsAsync = ref.watch(projectsProvider);
    final colors = context.appColors;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) NavigationUtils.safePopOrGo(context, '/more');
      },
      child: Scaffold(
        backgroundColor: colors.background,
        appBar: AppBar(
          backgroundColor: colors.surface,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () => NavigationUtils.safePopOrGo(context, '/more'),
          ),
          title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Business', style: TextStyle(color: colors.textPrimary, fontWeight: FontWeight.bold, fontSize: 20)),
            Text('Today\'s business command center', style: TextStyle(color: colors.textSecondary, fontSize: 12)),
          ],
        ),
        iconTheme: IconThemeData(color: colors.textPrimary),
        actions: [
          IconButton(
            icon: Icon(Icons.settings_outlined, color: colors.textPrimary),
            onPressed: () => _showSettingsDialog(context, ref, colors),
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: 16),
            _buildQuickAccess(context, colors),
            const SizedBox(height: 24),
            analyticsAsync.when(
              skipLoadingOnReload: true,
              data: (analytics) => Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _buildHealthSummaryCards(analytics, projectsAsync, colors),
                  ],
                ),
              ),
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (err, _) => Center(child: Text('Error: $err', style: TextStyle(color: colors.expense))),
            ),
            const SizedBox(height: 32),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: _buildSectionHeader('TODAY\'S AGENDA', colors),
            ),
            const SizedBox(height: 12),
            _buildAgendaSection(agendaAsync, colors, context),
            const SizedBox(height: 40),
          ],
        ),
      ),
    ));
  }

  Widget _buildQuickAccess(BuildContext context, AppColorsExtension colors) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          _buildQuickButton(context, 'Clients', Icons.business_center, '/clients', colors),
          _buildQuickButton(context, 'Projects', Icons.work, '/projects', colors),
          _buildQuickButton(context, 'Follow-ups', Icons.pending_actions, '/business/follow-ups', colors),
          _buildQuickButton(context, 'Pending', Icons.schedule, '/pending-payments', colors),
          _buildQuickButton(context, 'Transactions', Icons.receipt_long, '/transactions', colors),
          _buildQuickButton(context, 'Notes', FluentIcons.note_24_regular, '/notes?type=business', colors),
        ],
      ),
    );
  }

  Widget _buildQuickButton(BuildContext context, String title, IconData icon, String route, AppColorsExtension colors) {
    return Padding(
      padding: const EdgeInsets.only(right: 12),
      child: InkWell(
        onTap: () => context.push(route),
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: colors.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: colors.border),
          ),
          child: Row(
            children: [
              Icon(icon, color: colors.primary, size: 20),
              const SizedBox(width: 8),
              Text(title, style: TextStyle(color: colors.textPrimary, fontWeight: FontWeight.w600)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHealthSummaryCards(BusinessAnalyticsData analytics, AsyncValue projectsAsync, AppColorsExtension colors) {
    final activeProjectsCount = projectsAsync.value?.where((p) => p.status == 'active').length ?? 0;
    
    // Revenue, expenses and profit are for the current month; receivables
    // and overdue are everything still owed, whenever it was billed.
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _buildSectionHeader('This month', colors),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(child: _buildMetricCard('Revenue', analytics.monthlyIncome, colors.income, colors)),
            const SizedBox(width: 12),
            Expanded(child: _buildMetricCard('Expenses', analytics.monthlyExpense, colors.expense, colors)),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(child: _buildMetricCard('Net Profit', analytics.monthlyProfit, analytics.monthlyProfit >= 0 ? colors.income : colors.expense, colors)),
            const SizedBox(width: 12),
            Expanded(
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: colors.surface,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: colors.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Active Projects', style: TextStyle(color: colors.textSecondary, fontSize: 13)),
                    const SizedBox(height: 8),
                    Text('$activeProjectsCount', style: TextStyle(color: colors.textPrimary, fontSize: 20, fontWeight: FontWeight.bold)),
                  ],
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),
        _buildSectionHeader('Still owed to you', colors),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(child: _buildMetricCard('Receivables', analytics.receivableAging.totalOutstanding, Colors.orange, colors)),
            const SizedBox(width: 12),
            Expanded(child: _buildMetricCard('Overdue', analytics.receivableAging.overdueAmount, colors.expense, colors)),
          ],
        ),
      ],
    ).animate().fadeIn(duration: 400.ms).slideY(begin: 0.1, end: 0, curve: Curves.easeOutCubic);
  }

  Widget _buildMetricCard(String title, double amount, Color color, AppColorsExtension colors) {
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
          Text(title, style: TextStyle(color: colors.textSecondary, fontSize: 13)),
          const SizedBox(height: 8),
          AmountText(amount: amount, style: TextStyle(color: color, fontSize: 20, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title, AppColorsExtension colors) {
    return Text(
      title.toUpperCase(),
      style: TextStyle(color: colors.textSecondary, fontSize: 12, fontWeight: FontWeight.bold, letterSpacing: 1.2),
    );
  }

  Widget _buildAgendaSection(AsyncValue<List<BusinessAgendaItem>> agendaAsync, AppColorsExtension colors, BuildContext context) {
    return agendaAsync.when(
      skipLoadingOnReload: true,
      data: (items) {
        if (items.isEmpty) {
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Container(
              padding: const EdgeInsets.all(32),
              decoration: BoxDecoration(
                color: colors.surface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: colors.border),
              ),
              child: Center(
                child: Column(
                  children: [
                    Icon(Icons.check_circle_outline, color: colors.primary, size: 48),
                    const SizedBox(height: 16),
                    Text('No urgent business actions today.', style: TextStyle(color: colors.textSecondary, fontSize: 16)),
                  ],
                ),
              ),
            ),
          );
        }

        final topItems = items.take(5).toList();
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Column(
            children: [
              ...topItems.map((item) => _buildAgendaCard(item, colors, context)),
              if (items.length > 5)
                TextButton(
                  onPressed: () {
                    // Navigate to full list or expanded view if supported in future
                  },
                  child: Text('View All (${items.length})', style: TextStyle(color: colors.primary)),
                ),
            ],
          ),
        ).animate().fadeIn(duration: 500.ms).slideX(begin: 0.1, end: 0, curve: Curves.easeOutCubic);
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (err, _) => Center(child: Text('Error: $err', style: TextStyle(color: colors.expense))),
    );
  }

  Widget _buildAgendaCard(BusinessAgendaItem item, AppColorsExtension colors, BuildContext context) {
    Color getPriorityColor() {
      if (item.priority == BusinessAgendaPriority.urgent) return colors.expense;
      if (item.priority == BusinessAgendaPriority.today) return Colors.orange;
      return colors.primary;
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: () => context.push(item.route),
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: colors.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: colors.border),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.02),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                width: 4,
                height: 40,
                decoration: BoxDecoration(
                  color: getPriorityColor(),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(item.title, style: TextStyle(color: colors.textPrimary, fontWeight: FontWeight.bold, fontSize: 15)),
                    const SizedBox(height: 4),
                    Text(item.description, style: TextStyle(color: colors.textSecondary, fontSize: 13)),
                  ],
                ),
              ),
              if (item.amount != null)
                AmountText(amount: item.amount!, style: TextStyle(color: colors.textPrimary, fontWeight: FontWeight.bold)),
              if (item.amount == null)
                Icon(Icons.chevron_right, color: colors.textSecondary),
            ],
          ),
        ),
      ),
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
                ElevatedButton(
                  onPressed: () {
                    ref.read(businessSettingsProvider.notifier).setTaxReservePercent(tempVal);
                    Navigator.pop(ctx);
                  },
                  style: ElevatedButton.styleFrom(backgroundColor: colors.primary),
                  child: const Text('Save', style: TextStyle(color: Colors.white)),
                ),
              ],
            );
          },
        );
      },
    );
  }
}
