import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_colors_extension.dart';
import '../../../core/utils/navigation_utils.dart';
import '../../../core/widgets/amount_text.dart';
import '../../../core/widgets/app_ui.dart';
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
          backgroundColor: colors.background,
          leading: IconButton(
            tooltip: 'Back',
            icon: const Icon(FluentIcons.arrow_left_24_regular),
            onPressed: () => NavigationUtils.safePopOrGo(context, '/more'),
          ),
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Business', style: TextStyle(color: colors.textPrimary, fontWeight: FontWeight.w700, fontSize: 18)),
              Text('Today at a glance', style: TextStyle(color: colors.textSecondary, fontSize: 12, fontWeight: FontWeight.w500)),
            ],
          ),
          actions: [
            IconButton(
              tooltip: 'Business settings',
              icon: Icon(FluentIcons.settings_24_regular, color: colors.primaryDark),
              onPressed: () => _showSettingsDialog(context, ref, colors),
            ),
            const SizedBox(width: 4),
          ],
        ),
        body: ListView(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
          children: [
            _buildQuickAccess(context, colors),
            const SizedBox(height: 24),
            analyticsAsync.when(
              skipLoadingOnReload: true,
              data: (analytics) => _buildHealthSummaryCards(analytics, projectsAsync, colors),
              loading: () => const SkeletonList(rows: 3),
              error: (err, _) => Center(child: Text('Could not load business figures: $err', style: TextStyle(color: colors.expense))),
            ),
            const SizedBox(height: 24),
            agendaAsync.when(
              skipLoadingOnReload: true,
              data: (items) => _BusinessAgenda(items: items),
              loading: () => const Column(children: [SectionHeader(title: "Today's agenda"), SkeletonList(rows: 2)]),
              error: (err, _) => Center(child: Text('Could not load the agenda: $err', style: TextStyle(color: colors.expense))),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickAccess(BuildContext context, AppColorsExtension colors) {
    final tiles = [
      _quickTile(context, 'Clients', FluentIcons.person_24_regular, colors.transfer, '/clients'),
      _quickTile(context, 'Projects', FluentIcons.clipboard_task_24_regular, colors.pending, '/projects'),
      _quickTile(context, 'Follow-ups', FluentIcons.person_clock_24_regular, Colors.purple, '/business/follow-ups'),
      _quickTile(context, 'Pending', FluentIcons.timer_24_regular, colors.expense, '/pending-payments'),
      _quickTile(context, 'Transactions', FluentIcons.list_24_regular, colors.primary, '/transactions'),
      _quickTile(context, 'Notes', FluentIcons.note_24_regular, Colors.amber.shade700, '/notes?type=business'),
    ];
    Widget row(List<Widget> items) => Row(
          children: [
            for (var i = 0; i < items.length; i++) ...[
              if (i > 0) const SizedBox(width: 10),
              Expanded(child: items[i]),
            ],
          ],
        );
    return Column(
      children: [
        row(tiles.sublist(0, 3)),
        const SizedBox(height: 10),
        row(tiles.sublist(3)),
      ],
    );
  }

  Widget _quickTile(BuildContext context, String title, IconData icon, Color color, String route) {
    final colors = context.appColors;
    return AppCard(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 4),
      radius: 18,
      onTap: () => context.push(route),
      child: Column(
        children: [
          IconTile(icon: icon, color: color, size: 40, iconSize: 21),
          const SizedBox(height: 8),
          Text(title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(color: colors.textPrimary, fontSize: 12.5, fontWeight: FontWeight.w700)),
        ],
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
        const SectionHeader(title: 'This month'),
        Row(
          children: [
            Expanded(child: _buildMetricCard('Revenue', analytics.monthlyIncome, colors.income, FluentIcons.arrow_down_left_24_regular, colors)),
            const SizedBox(width: 10),
            Expanded(child: _buildMetricCard('Expenses', analytics.monthlyExpense, colors.expense, FluentIcons.arrow_up_right_24_regular, colors)),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: _buildMetricCard('Net profit', analytics.monthlyProfit,
                  analytics.monthlyProfit >= 0 ? colors.income : colors.expense, FluentIcons.money_24_regular, colors),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: AppCard(
                padding: const EdgeInsets.all(14),
                radius: 18,
                child: Row(
                  children: [
                    IconTile(icon: FluentIcons.clipboard_task_24_regular, color: colors.pending, size: 36, iconSize: 18),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Active projects',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(color: colors.textSecondary, fontSize: 12, fontWeight: FontWeight.w600)),
                          const SizedBox(height: 2),
                          Text('$activeProjectsCount', style: TextStyle(color: colors.textPrimary, fontSize: 16, fontWeight: FontWeight.w800)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 22),
        const SectionHeader(title: 'Still owed to you'),
        Row(
          children: [
            Expanded(child: _buildMetricCard('Receivables', analytics.receivableAging.totalOutstanding, colors.pending, FluentIcons.timer_24_regular, colors)),
            const SizedBox(width: 10),
            Expanded(child: _buildMetricCard('Overdue', analytics.receivableAging.overdueAmount, colors.expense, FluentIcons.warning_24_regular, colors)),
          ],
        ),
      ],
    ).animate().fadeIn(duration: 350.ms).slideY(begin: 0.05, end: 0, curve: Curves.easeOutCubic);
  }

  Widget _buildMetricCard(String title, double amount, Color color, IconData icon, AppColorsExtension colors) {
    return AppCard(
      padding: const EdgeInsets.all(14),
      radius: 18,
      child: Row(
        children: [
          IconTile(icon: icon, color: color, size: 36, iconSize: 18),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(color: colors.textSecondary, fontSize: 12, fontWeight: FontWeight.w600)),
                const SizedBox(height: 2),
                AmountText(amount: amount, style: TextStyle(color: color, fontSize: 16, fontWeight: FontWeight.w800)),
              ],
            ),
          ),
        ],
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

/// Business to-dos for today, urgent first; five shown, See all for the rest.
class _BusinessAgenda extends StatefulWidget {
  final List<BusinessAgendaItem> items;
  const _BusinessAgenda({required this.items});

  @override
  State<_BusinessAgenda> createState() => _BusinessAgendaState();
}

class _BusinessAgendaState extends State<_BusinessAgenda> {
  static const _collapsedCount = 5;
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final items = widget.items;
    final shown = _expanded ? items : items.take(_collapsedCount).toList();
    final anyUrgent = items.any((i) => i.priority == BusinessAgendaPriority.urgent);

    Color priorityColor(BusinessAgendaItem item) => switch (item.priority) {
          BusinessAgendaPriority.urgent => colors.expense,
          BusinessAgendaPriority.today => colors.pending,
          _ => colors.primary,
        };
    IconData priorityIcon(BusinessAgendaItem item) => switch (item.priority) {
          BusinessAgendaPriority.urgent => FluentIcons.warning_24_regular,
          BusinessAgendaPriority.today => FluentIcons.clock_24_regular,
          _ => FluentIcons.calendar_ltr_24_regular,
        };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(
          title: "Today's agenda",
          count: items.length,
          countColor: anyUrgent ? colors.expense : colors.pending,
          actionLabel: items.length > _collapsedCount ? (_expanded ? 'Show less' : 'See all') : null,
          onAction: () => setState(() => _expanded = !_expanded),
        ),
        if (items.isEmpty)
          AppCard(
            child: Row(
              children: [
                IconTile(icon: FluentIcons.checkmark_circle_24_regular, color: colors.income),
                const SizedBox(width: 12),
                Expanded(
                  child: Text('Nothing urgent for your business today.',
                      style: TextStyle(color: colors.textSecondary, fontSize: 14, fontWeight: FontWeight.w500)),
                ),
              ],
            ),
          )
        else
          AnimatedSize(
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOutCubic,
            alignment: Alignment.topCenter,
            child: AppListGroup(
              children: [
                for (final item in shown)
                  AppListRow(
                    icon: priorityIcon(item),
                    iconColor: priorityColor(item),
                    title: item.title,
                    subtitle: item.description,
                    trailing: item.amount == null
                        ? null
                        : AmountText(
                            amount: item.amount!,
                            style: TextStyle(color: colors.textPrimary, fontWeight: FontWeight.w800, fontSize: 15),
                          ),
                    showChevron: item.amount == null,
                    onTap: () => context.push(item.route),
                  ),
              ],
            ),
          ),
      ],
    );
  }
}
