import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:fluentui_system_icons/fluentui_system_icons.dart';
import 'package:finance_manager/core/theme/app_colors_extension.dart';
import '../../../core/widgets/app_ui.dart';
import '../../../core/widgets/transaction_card.dart';
import '../../investments/providers/investments_provider.dart';
import '../../settings/providers/settings_provider.dart';
import '../../transactions/providers/transactions_display_provider.dart';
import '../providers/dashboard_provider.dart';
import '../providers/today_action_provider.dart';
import '../../voice/widgets/voice_transaction_dialog.dart';
import '../../../core/widgets/money_text.dart';

/// Home: today's position at a glance, what needs doing, and the latest
/// activity.
class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  /// Currency colour on the green card: a pale mint that reads on green.
  static const _heroCurrency = Color(0xFFC8F0D6);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.appColors;
    final totalBalanceAsync = ref.watch(totalBalanceProvider);
    final availableBalanceAsync = ref.watch(availableBalanceProvider);
    final dailySafeSpendAsync = ref.watch(dailySafeSpendProvider);
    final summaryAsync = ref.watch(currentMonthSummaryProvider);
    final todayActionsAsync = ref.watch(todayActionProvider);
    final tradingAsync = ref.watch(tradingCapitalProvider);
    final investmentsAsync = ref.watch(investmentsProvider)
        .whenData((list) => list.fold<double>(0.0, (sum, i) => sum + i.currentValue));
    final isPrivate = ref.watch(privacyModeProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () async {
            // ignore: unused_result
            ref.refresh(totalBalanceProvider);
            // ignore: unused_result
            ref.refresh(availableBalanceProvider);
            // ignore: unused_result
            ref.refresh(dailySafeSpendProvider);
            // ignore: unused_result
            ref.refresh(currentMonthSummaryProvider);
            // ignore: unused_result
            ref.refresh(recentTransactionsProvider);
            // ignore: unused_result
            ref.refresh(todayActionProvider);
          },
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
            children: [
              // Header
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          DateFormat('EEEE, d MMMM').format(DateTime.now()),
                          style: TextStyle(color: colors.textSecondary, fontSize: 13, fontWeight: FontWeight.w600),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Today',
                          style: TextStyle(color: colors.textPrimary, fontSize: 28, fontWeight: FontWeight.w800, letterSpacing: -0.5),
                        ),
                      ],
                    ),
                  ),
                  _RoundButton(
                    icon: FluentIcons.search_24_regular,
                    tooltip: 'Search',
                    onTap: () => context.push('/search'),
                  ),
                  const SizedBox(width: 8),
                  _RoundButton(
                    icon: FluentIcons.mic_24_regular,
                    tooltip: 'Voice add',
                    onTap: () async {
                      final result = await showDialog<bool>(
                        context: context,
                        builder: (ctx) => const VoiceTransactionDialog(),
                      );
                      if (result == true && context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Transaction saved via Voice Add')),
                        );
                      }
                    },
                  ),
                  const SizedBox(width: 8),
                  _RoundButton(
                    icon: FluentIcons.person_24_regular,
                    tooltip: 'Settings',
                    filled: true,
                    onTap: () => context.push('/settings'),
                  ),
                ],
              ),
              const SizedBox(height: 18),

              // Which view: this one, or the Business and People dashboards.
              AppSegmented<String>(
                segments: const [
                  AppSegment('overview', 'Overview', icon: FluentIcons.home_20_regular),
                  AppSegment('business', 'Business', icon: FluentIcons.briefcase_20_regular),
                  AppSegment('people', 'People', icon: FluentIcons.people_20_regular),
                ],
                selected: 'overview',
                onChanged: (view) {
                  if (view == 'business') context.push('/business');
                  if (view == 'people') context.push('/people-money');
                },
              ),
              const SizedBox(height: 18),

              // Net worth card
              Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: isDark
                        ? const [Color(0xFF177C40), Color(0xFF0D532A)]
                        : [colors.primary, colors.primaryDark],
                  ),
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                      color: colors.primary.withValues(alpha: isDark ? 0.15 : 0.28),
                      blurRadius: 24,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                padding: const EdgeInsets.fromLTRB(20, 10, 10, 18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          'Confirmed net worth',
                          style: TextStyle(color: Colors.white.withValues(alpha: 0.85), fontSize: 13, fontWeight: FontWeight.w600),
                        ),
                        const Spacer(),
                        IconButton(
                          tooltip: isPrivate ? 'Show amounts' : 'Hide amounts',
                          onPressed: () => ref.read(appSettingsProvider.notifier).togglePrivacyMode(),
                          icon: Icon(
                            isPrivate ? FluentIcons.eye_off_24_regular : FluentIcons.eye_24_regular,
                            color: Colors.white.withValues(alpha: 0.85),
                            size: 22,
                          ),
                        ),
                      ],
                    ),
                    Padding(
                      padding: const EdgeInsets.only(right: 10),
                      child: totalBalanceAsync.when(
                        skipLoadingOnReload: true,
                        data: (balance) => MoneyText(
                          balance,
                          currencyColor: _heroCurrency,
                          style: const TextStyle(color: Colors.white, fontSize: 34, fontWeight: FontWeight.w800, letterSpacing: -0.5),
                        ),
                        loading: () => const SizedBox(
                          height: 42,
                          child: Align(
                            alignment: Alignment.centerLeft,
                            child: SizedBox(width: 22, height: 22, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2)),
                          ),
                        ),
                        error: (err, _) => const Text('Could not load', style: TextStyle(color: Colors.white)),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Padding(
                      padding: const EdgeInsets.only(right: 10),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Row(
                          children: [
                            Expanded(child: _heroStat('Expected', totalBalanceAsync)),
                            Container(width: 1, height: 34, color: Colors.white24),
                            const SizedBox(width: 14),
                            Expanded(child: _heroStat('Safe to spend today', dailySafeSpendAsync)),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ).animate().fadeIn(duration: 400.ms).slideY(begin: 0.06, end: 0, curve: Curves.easeOutCubic),
              const SizedBox(height: 16),

              // Quick actions
              Row(
                children: [
                  Expanded(
                    child: _QuickAction(
                      label: 'Expense',
                      icon: FluentIcons.arrow_up_right_24_regular,
                      color: colors.expense,
                      onTap: () => context.push('/add-transaction?type=expense&moneyAction=normal_expense'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _QuickAction(
                      label: 'Income',
                      icon: FluentIcons.arrow_down_left_24_regular,
                      color: colors.income,
                      onTap: () => context.push('/add-transaction?type=income&moneyAction=normal_income'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _QuickAction(
                      label: 'Transfer',
                      icon: FluentIcons.arrow_swap_24_regular,
                      color: colors.transfer,
                      onTap: () => context.push('/add-transaction?type=transfer&moneyAction=normal_transfer'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _QuickAction(
                      label: 'Pay bill',
                      icon: FluentIcons.receipt_24_regular,
                      color: colors.pending,
                      onTap: () => context.push('/bills/add'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 26),

              // Needs attention
              todayActionsAsync.when(
                skipLoadingOnReload: true,
                data: (items) => _NeedsAttention(items: items),
                loading: () => const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SectionHeader(title: 'Needs attention'),
                    SkeletonList(rows: 2),
                  ],
                ),
                error: (err, _) => Text('Could not load what needs attention: $err', style: TextStyle(color: colors.expense)),
              ),
              const SizedBox(height: 26),

              // At a glance
              const SectionHeader(title: 'At a glance'),
              Row(
                children: [
                  Expanded(
                    child: _MetricTile(
                      title: 'Available',
                      value: availableBalanceAsync,
                      icon: FluentIcons.wallet_24_regular,
                      color: colors.primary,
                      onTap: () => context.push('/accounts'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _MetricTile(
                      title: 'Left this month',
                      value: summaryAsync.whenData((s) => s.income - s.expense),
                      icon: FluentIcons.calculator_24_regular,
                      color: colors.transfer,
                      onTap: () => context.go('/reports'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: _MetricTile(
                      title: 'Trading capital',
                      value: tradingAsync,
                      icon: FluentIcons.data_line_24_regular,
                      color: Colors.purple,
                      onTap: () => context.push('/trading'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _MetricTile(
                      title: 'Investments',
                      value: investmentsAsync,
                      icon: FluentIcons.arrow_trending_lines_24_regular,
                      color: Colors.teal,
                      onTap: () => context.push('/investments'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 26),

              // Recent
              SectionHeader(
                title: 'Recent',
                actionLabel: 'See all',
                onAction: () => context.go('/transactions'),
              ),
              ref.watch(recentTransactionsDisplayProvider).when(
                skipLoadingOnReload: true,
                data: (displayData) {
                  if (displayData.isEmpty) {
                    return AppCard(
                      child: AppEmptyState(
                        icon: FluentIcons.receipt_24_regular,
                        title: 'No transactions yet',
                        message: 'Add your first one with the + button below.',
                        actionLabel: 'Add transaction',
                        onAction: () => context.push('/add-transaction'),
                      ),
                    );
                  }
                  return AppListGroup(
                    children: [
                      for (final data in displayData)
                        TransactionCard(
                          data: data,
                          grouped: true,
                          isPrivacyMode: isPrivate,
                          onTap: () => context.push('/transactions/${data.id}'),
                        ),
                    ],
                  );
                },
                loading: () => const SkeletonList(rows: 3),
                error: (err, stack) => Center(child: Text('Could not load transactions: $err')),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _heroStat(String label, AsyncValue<double> value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(color: Colors.white.withValues(alpha: 0.75), fontSize: 12, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 3),
        value.when(
          skipLoadingOnReload: true,
          data: (v) => MoneyText(
            v,
            currencyColor: _heroCurrency,
            style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w800),
          ),
          loading: () => const SizedBox(height: 20),
          error: (_, __) => const Text('—', style: TextStyle(color: Colors.white)),
        ),
      ],
    );
  }
}

/// A 44 px round header button.
class _RoundButton extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;
  final bool filled;

  const _RoundButton({required this.icon, required this.tooltip, required this.onTap, this.filled = false});

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Tooltip(
      message: tooltip,
      child: Material(
        color: filled ? colors.primary.withValues(alpha: 0.12) : colors.surface,
        shape: CircleBorder(side: BorderSide(color: filled ? Colors.transparent : colors.border)),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onTap,
          child: SizedBox(
            width: 44,
            height: 44,
            child: Icon(icon, size: 22, color: colors.primaryDark),
          ),
        ),
      ),
    );
  }
}

/// One of the four quick-add tiles.
class _QuickAction extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _QuickAction({required this.label, required this.icon, required this.color, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return AppCard(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 4),
      radius: 18,
      onTap: onTap,
      child: Column(
        children: [
          IconTile(icon: icon, color: color, size: 42, iconSize: 22),
          const SizedBox(height: 8),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(color: colors.textPrimary, fontSize: 12.5, fontWeight: FontWeight.w700),
          ),
        ],
      ),
    );
  }
}

/// Bills, renewals, money owed and follow-ups that need doing; overdue ones
/// first. Shows three, with See all for the rest.
class _NeedsAttention extends StatefulWidget {
  final List<TodayActionItem> items;
  const _NeedsAttention({required this.items});

  @override
  State<_NeedsAttention> createState() => _NeedsAttentionState();
}

class _NeedsAttentionState extends State<_NeedsAttention> {
  static const _collapsedCount = 3;
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final items = widget.items;
    final anyOverdue = items.any((i) => i.overdue);
    final shown = _expanded ? items : items.take(_collapsedCount).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(
          title: 'Needs attention',
          count: items.length,
          countColor: anyOverdue ? colors.expense : colors.pending,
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
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text("You're all caught up",
                          style: TextStyle(color: colors.textPrimary, fontSize: 15, fontWeight: FontWeight.w700)),
                      const SizedBox(height: 2),
                      Text('No bills, renewals or payments due in the next 3 days.',
                          style: TextStyle(color: colors.textSecondary, fontSize: 13)),
                    ],
                  ),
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
                    icon: item.icon,
                    iconColor: item.color,
                    title: item.title,
                    subtitleWidget: Row(
                      children: [
                        if (item.overdue) ...[
                          StatusPill(label: 'Overdue', color: colors.expense),
                          const SizedBox(width: 6),
                        ],
                        Flexible(
                          child: Text(
                            item.subtitle,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(color: colors.textSecondary, fontSize: 13, fontWeight: FontWeight.w500),
                          ),
                        ),
                      ],
                    ),
                    trailing: item.amount == null
                        ? null
                        : MoneyText(
                            item.amount!,
                            tone: item.moneyIn ? MoneyTone.income : MoneyTone.expense,
                            style: TextStyle(color: colors.textPrimary, fontSize: 15, fontWeight: FontWeight.w800),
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

/// A small figure card in the "At a glance" grid.
class _MetricTile extends StatelessWidget {
  final String title;
  final AsyncValue<double> value;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _MetricTile({required this.title, required this.value, required this.icon, required this.color, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return AppCard(
      padding: const EdgeInsets.all(14),
      radius: 18,
      onTap: onTap,
      child: Row(
        children: [
          IconTile(icon: icon, color: color, size: 38, iconSize: 19),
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
                value.when(
                  skipLoadingOnReload: true,
                  data: (v) => MoneyText(v, style: TextStyle(color: colors.textPrimary, fontWeight: FontWeight.w800, fontSize: 15)),
                  loading: () => const SkeletonBox(width: 60, height: 14),
                  error: (err, _) => Text('—', style: TextStyle(color: colors.textSecondary)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
