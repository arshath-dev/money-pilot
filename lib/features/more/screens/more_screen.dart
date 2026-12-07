import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:fluentui_system_icons/fluentui_system_icons.dart';
import '../../../core/theme/app_colors_extension.dart';
import '../../../core/widgets/app_ui.dart';
import '../../../core/widgets/money_text.dart';
import '../../bills/providers/bills_provider.dart';
import '../../budgets/providers/budgets_provider.dart';
import '../../dashboard/providers/dashboard_provider.dart';
import '../../goals/providers/goals_provider.dart';
import '../../pending/providers/pending_payments_provider.dart';
import '../../settings/providers/settings_provider.dart';
import '../../subscriptions/providers/subscriptions_provider.dart';
import '../../todo/providers/todo_provider.dart';

/// One place in the app the More screen links to.
class _Entry {
  final String title;
  final IconData icon;
  final Color color;
  final String route;

  /// Other words people may search for.
  final String keywords;

  /// A live status line under the title.
  final Widget? subtitle;

  const _Entry(this.title, this.icon, this.color, this.route, {this.keywords = '', this.subtitle});

  bool matches(String query) => '$title $keywords'.toLowerCase().contains(query);
}

/// Every feature and setting, in groups with live status lines, a search
/// box and shortcuts to the most used places.
class MoreScreen extends ConsumerStatefulWidget {
  const MoreScreen({super.key});

  @override
  ConsumerState<MoreScreen> createState() => _MoreScreenState();
}

class _MoreScreenState extends ConsumerState<MoreScreen> {
  final _searchController = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Widget _status(String text, {Color? color}) {
    final colors = context.appColors;
    return Text(
      text,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: TextStyle(color: color ?? colors.textSecondary, fontSize: 13, fontWeight: FontWeight.w500),
    );
  }

  Widget _moneyStatus(String label, double amount, {required bool moneyIn}) {
    final colors = context.appColors;
    final style = TextStyle(color: colors.textSecondary, fontSize: 13, fontWeight: FontWeight.w500);
    return Text.rich(
      TextSpan(children: [
        TextSpan(text: '$label '),
        MoneyText.span(
          context,
          amount,
          tone: moneyIn ? MoneyTone.income : MoneyTone.expense,
          style: style.copyWith(color: colors.textPrimary, fontWeight: FontWeight.w700),
        ),
      ]),
      style: style,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
    );
  }

  String _count(int n, String one, [String? many]) => '$n ${n == 1 ? one : (many ?? '${one}s')}';

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    ref.watch(privacyModeProvider); // amounts in the status lines
    final now = DateTime.now();
    final weekAhead = now.add(const Duration(days: 7));

    // Live status lines; blank while loading or if a list fails to load.
    final accounts = ref.watch(accountsProvider).valueOrNull;
    final budgets = ref.watch(budgetsProvider).valueOrNull;
    final bills = ref.watch(billsProvider).valueOrNull;
    final subs = ref.watch(subscriptionsProvider).valueOrNull;
    final pendings = ref.watch(pendingPaymentsProvider).valueOrNull;
    final goals = ref.watch(goalsProvider).valueOrNull;
    final todos = ref.watch(todosProvider).valueOrNull;
    final todoAttention = ref.watch(todoAttentionProvider);

    Widget? billsStatus;
    if (bills != null) {
      final unpaid = bills.where((b) => b.status != 'paid').toList();
      final overdue = unpaid.where((b) => b.dueDate.isBefore(now)).length;
      final dueSoon = unpaid.where((b) => !b.dueDate.isBefore(now) && b.dueDate.isBefore(weekAhead)).length;
      billsStatus = bills.isEmpty
          ? _status('No bills yet')
          : overdue > 0
              ? _status('$overdue overdue', color: colors.expense)
              : dueSoon > 0
                  ? _status('$dueSoon due this week', color: colors.pending)
                  : _status('All paid up');
    }

    Widget? subsStatus;
    if (subs != null) {
      final active = subs.where((s) => s.status == 'active').toList()
        ..sort((a, b) => a.nextRenewalDate.compareTo(b.nextRenewalDate));
      final next = active.where((s) => s.nextRenewalDate.isBefore(weekAhead)).firstOrNull;
      subsStatus = active.isEmpty
          ? _status('None active')
          : next != null
              ? _status('${next.name} renews soon', color: colors.pending)
              : _status(_count(active.length, 'active', 'active'));
    }

    Widget? pendingStatus;
    if (pendings != null) {
      double owedToYou = 0, youOwe = 0;
      for (final p in pendings.where((p) => p.status != 'paid')) {
        final left = p.remainingAmount ?? p.amount;
        if (p.type == 'payable') {
          youOwe += left;
        } else {
          owedToYou += left;
        }
      }
      pendingStatus = owedToYou > 0
          ? _moneyStatus('Owed to you', owedToYou, moneyIn: true)
          : youOwe > 0
              ? _moneyStatus('You owe', youOwe, moneyIn: false)
              : _status('Nothing pending');
    }

    final goalsStatus = goals == null
        ? null
        : _status(goals.isEmpty ? 'No goals yet' : _count(goals.where((g) => g.status != 'completed').length, 'active goal'));

    Widget? todoStatus;
    if (todos != null) {
      final open = todos.where((t) => !t.isDone).length;
      final (:overdue, :dueToday) = todoAttention;
      todoStatus = overdue > 0
          ? _status(dueToday > 0 ? '$dueToday due today · $overdue overdue' : '$overdue overdue', color: colors.expense)
          : dueToday > 0
              ? _status('$dueToday due today', color: colors.pending)
              : _status(open == 0 ? 'No open tasks' : _count(open, 'open task'));
    }

    final groups = <(String, List<_Entry>)>[
      ('Everyday', [
        _Entry('To-do', FluentIcons.task_list_square_ltr_24_regular, colors.primary, '/todo',
            keywords: 'task todo reminder checklist', subtitle: todoStatus),
        _Entry('Search everywhere', FluentIcons.search_24_regular, colors.primary, '/search', keywords: 'find'),
        _Entry('Notes', FluentIcons.note_24_regular, Colors.amber.shade700, '/notes'),
        _Entry('Currency converter', FluentIcons.currency_dollar_euro_24_regular, colors.transfer, '/currency-converter',
            keywords: 'exchange rate fx', subtitle: _status('Live market rates')),
      ]),
      ('Accounts & setup', [
        _Entry('Accounts', FluentIcons.wallet_24_regular, colors.primary, '/accounts',
            keywords: 'bank cash card wallet', subtitle: accounts == null ? null : _status(_count(accounts.length, 'account'))),
        _Entry('Budgets', FluentIcons.target_24_regular, colors.pending, '/budgets',
            keywords: 'limit', subtitle: budgets == null ? null : _status(budgets.isEmpty ? 'No budgets yet' : _count(budgets.length, 'budget'))),
        const _Entry('Categories', FluentIcons.apps_24_regular, Colors.indigo, '/categories'),
        const _Entry('Life areas', FluentIcons.data_pie_24_regular, Colors.teal, '/life-areas'),
      ]),
      ('Bills & payments', [
        _Entry('Bills', FluentIcons.receipt_24_regular, colors.pending, '/bills', keywords: 'utility rent due', subtitle: billsStatus),
        _Entry('Subscriptions', FluentIcons.arrow_sync_24_regular, colors.transfer, '/subscriptions', keywords: 'renew recurring', subtitle: subsStatus),
        _Entry('Pending money', FluentIcons.timer_24_regular, colors.expense, '/pending-payments',
            keywords: 'owe owed receivable payable debt', subtitle: pendingStatus),
        const _Entry('People money', FluentIcons.people_24_regular, Colors.pink, '/people-money', keywords: 'friends lend borrow'),
      ]),
      ('Assets & goals', [
        const _Entry('Trading', FluentIcons.data_line_24_regular, Colors.purple, '/trading', keywords: 'stocks broker'),
        const _Entry('Investments', FluentIcons.arrow_trending_lines_24_regular, Colors.teal, '/investments', keywords: 'portfolio mutual fund'),
        _Entry('Savings goals', FluentIcons.flag_24_regular, colors.income, '/goals', keywords: 'save target', subtitle: goalsStatus),
        const _Entry('Wishlist', FluentIcons.heart_24_regular, Colors.pink, '/wishlist', keywords: 'want buy'),
        const _Entry('Purchase log', FluentIcons.shopping_bag_24_regular, Colors.brown, '/purchase-log', keywords: 'items shop'),
      ]),
      ('Planning', [
        _Entry('Monthly money plan', FluentIcons.data_usage_24_regular, colors.primary, '/monthly-money-plan', keywords: 'plan'),
        _Entry('Travel', FluentIcons.airplane_take_off_24_regular, colors.transfer, '/travel', keywords: 'trip'),
        _Entry('Spending calendar', FluentIcons.calendar_ltr_24_regular, colors.expense, '/calendar'),
        _Entry('Income calendar', FluentIcons.calendar_month_24_regular, colors.income, '/income-calendar'),
        const _Entry('Cash audit', FluentIcons.calculator_24_regular, Colors.blueGrey, '/cash-audit', keywords: 'count reconcile'),
      ]),
      ('Business', [
        const _Entry('Business dashboard', FluentIcons.briefcase_24_regular, Colors.indigo, '/business', keywords: 'work'),
        _Entry('Clients', FluentIcons.person_24_regular, colors.transfer, '/clients', keywords: 'customer'),
        _Entry('Projects', FluentIcons.clipboard_task_24_regular, colors.pending, '/projects'),
      ]),
      ('Intelligence', [
        _Entry('Ask MoneyPilot', FluentIcons.sparkle_24_regular, colors.primary, '/ask-moneypilot', keywords: 'ai chat assistant'),
        _Entry('Smart insights', FluentIcons.lightbulb_24_regular, Colors.amber.shade700, '/insights', keywords: 'tips'),
        _Entry('Forecast', FluentIcons.arrow_trending_24_regular, colors.transfer, '/forecast', keywords: 'predict future'),
        const _Entry('AI settings', FluentIcons.brain_circuit_24_regular, Colors.purple, '/settings/ai', keywords: 'api key model'),
      ]),
      ('Settings & data', [
        const _Entry('Settings', FluentIcons.settings_24_regular, Colors.blueGrey, '/settings',
            keywords: 'theme dark currency privacy backup export lock'),
        _Entry('Secure vault', FluentIcons.lock_shield_24_regular, colors.income, '/secure-vault', keywords: 'password private'),
      ]),
    ];

    final query = _query.trim().toLowerCase();
    final visible = [
      for (final (name, entries) in groups)
        if (entries.any((e) => query.isEmpty || e.matches(query))) (name, entries.where((e) => query.isEmpty || e.matches(query)).toList()),
    ];

    return Scaffold(
      backgroundColor: colors.background,
      appBar: AppBar(
        title: const Text('More'),
        backgroundColor: colors.background,
        centerTitle: false,
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        children: [
          TextField(
            controller: _searchController,
            onChanged: (v) => setState(() => _query = v),
            decoration: InputDecoration(
              hintText: 'Find a feature or setting',
              prefixIcon: Icon(FluentIcons.search_24_regular, color: colors.textSecondary),
              suffixIcon: _query.isEmpty
                  ? null
                  : IconButton(
                      tooltip: 'Clear',
                      icon: const Icon(FluentIcons.dismiss_circle_24_filled),
                      onPressed: () => setState(() {
                        _searchController.clear();
                        _query = '';
                      }),
                    ),
              filled: true,
              fillColor: colors.surface,
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            ),
          ),
          const SizedBox(height: 16),

          if (query.isEmpty) ...[
            Row(
              children: [
                Expanded(child: _Shortcut(label: 'Accounts', icon: FluentIcons.wallet_24_regular, color: colors.primary, route: '/accounts')),
                const SizedBox(width: 10),
                Expanded(child: _Shortcut(label: 'Budgets', icon: FluentIcons.target_24_regular, color: colors.pending, route: '/budgets')),
                const SizedBox(width: 10),
                const Expanded(child: _Shortcut(label: 'Business', icon: FluentIcons.briefcase_24_regular, color: Colors.indigo, route: '/business')),
                const SizedBox(width: 10),
                const Expanded(child: _Shortcut(label: 'Trading', icon: FluentIcons.data_line_24_regular, color: Colors.purple, route: '/trading')),
              ],
            ),
            const SizedBox(height: 18),
          ],

          if (visible.isEmpty)
            AppCard(
              child: AppEmptyState(
                icon: FluentIcons.search_24_regular,
                title: 'Nothing called "${_query.trim()}"',
                message: 'Try another word, like bills, rates or backup.',
              ),
            ),

          for (final (name, entries) in visible) ...[
            GroupLabel(name),
            AppListGroup(
              children: [
                for (final e in entries)
                  AppListRow(
                    icon: e.icon,
                    iconColor: e.color,
                    title: e.title,
                    subtitleWidget: e.subtitle,
                    showChevron: true,
                    onTap: () => context.push(e.route),
                  ),
              ],
            ),
            const SizedBox(height: 18),
          ],
        ],
      ),
    );
  }
}

/// One of the four shortcut tiles at the top.
class _Shortcut extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color color;
  final String route;

  const _Shortcut({required this.label, required this.icon, required this.color, required this.route});

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return AppCard(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 4),
      radius: 18,
      onTap: () => context.push(route),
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
