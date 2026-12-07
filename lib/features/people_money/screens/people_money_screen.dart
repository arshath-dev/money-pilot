import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:fluentui_system_icons/fluentui_system_icons.dart';
import '../../../core/theme/app_colors_extension.dart';
import '../../../core/widgets/amount_text.dart';
import '../../../core/widgets/app_ui.dart';
import '../providers/people_money_provider.dart';
import '../../../core/widgets/money_text.dart';

class PeopleMoneyScreen extends ConsumerWidget {
  const PeopleMoneyScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.appColors;
    
    return Scaffold(
      backgroundColor: colors.background,
      appBar: AppBar(
        backgroundColor: colors.background,
        title: const Text('People money'),
      ),
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(child: _buildSummaryCards(context, ref)),
          SliverToBoxAdapter(child: _buildFilterChips(context, ref)),
          const SliverToBoxAdapter(child: SizedBox(height: 12)),
          _buildPersonLedgerList(context, ref),
          const SliverToBoxAdapter(child: SizedBox(height: 96)),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push('/people-money/add'),
        icon: const Icon(FluentIcons.add_24_regular),
        label: const Text('Add record'),
      ),
    );
  }

  Widget _buildSummaryCards(BuildContext context, WidgetRef ref) {
    final summaryAsync = ref.watch(peopleMoneySummaryProvider);
    final colors = context.appColors;

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
      child: summaryAsync.when(
        skipLoadingOnReload: true,
        data: (summary) => Column(
          children: [
            Row(
              children: [
                Expanded(child: _buildSummaryCard(context, 'Owes me', summary.owesMeTotal, colors.income, FluentIcons.arrow_down_left_24_regular, colors)),
                const SizedBox(width: 10),
                Expanded(child: _buildSummaryCard(context, 'I owe', summary.iOweTotal, colors.expense, FluentIcons.arrow_up_right_24_regular, colors)),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: _buildSummaryCard(
                      context, 'Received in ${DateFormat('MMM').format(DateTime.now())}', summary.receivedThisMonth, colors.income, FluentIcons.money_24_regular, colors),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _buildSummaryCard(
                      context, 'Uncertain', summary.uncertainTotal, colors.budgetWarning, FluentIcons.question_circle_24_regular, colors),
                ),
              ],
            ),
          ],
        ),
        loading: () => const SkeletonList(rows: 2),
        error: (e, st) => Center(child: Text('Could not load the summary: $e')),
      ),
    );
  }

  Widget _buildSummaryCard(BuildContext context, String title, double amount, Color valueColor, IconData icon, AppColorsExtension colors) {
    return AppCard(
      padding: const EdgeInsets.all(14),
      radius: 18,
      child: Row(
        children: [
          IconTile(icon: icon, color: valueColor, size: 36, iconSize: 18),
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
                AmountText(amount: amount, style: TextStyle(color: valueColor, fontSize: 16, fontWeight: FontWeight.w800)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChips(BuildContext context, WidgetRef ref) {
    final currentFilter = ref.watch(peopleMoneyFiltersProvider);
    final filters = ['All', 'Received', 'I owe', 'Owes me', 'Uncertain', 'Family', 'Friends', 'Girlfriend', 'Clients'];

    return SizedBox(
      height: 48,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
        itemCount: filters.length,
        itemBuilder: (context, index) {
          final filter = filters[index];
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: ChoiceChip(
              label: Text(filter),
              selected: filter == currentFilter,
              showCheckmark: false,
              onSelected: (selected) {
                if (selected) {
                  ref.read(peopleMoneyFiltersProvider.notifier).state = filter;
                }
              },
            ),
          );
        },
      ),
    );
  }

  Widget _buildPersonLedgerList(BuildContext context, WidgetRef ref) {
    final ledgersAsync = ref.watch(filteredPeopleLedgerProvider);
    final colors = context.appColors;

    return ledgersAsync.when(
      skipLoadingOnReload: true,
      data: (ledgers) {
        if (ledgers.isEmpty) {
          return SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            sliver: SliverToBoxAdapter(
              child: AppCard(
                child: AppEmptyState(
                  icon: FluentIcons.people_24_regular,
                  title: 'No one here yet',
                  message: 'Record money you lend, borrow or receive from people.',
                  actionLabel: 'Add record',
                  onAction: () => context.push('/people-money/add'),
                ),
              ),
            ),
          );
        }

        return SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          sliver: SliverToBoxAdapter(
            child: AppListGroup(
              children: [for (final ledger in ledgers) _buildPersonCard(context, ledger, colors)],
            ),
          ),
        );
      },
      loading: () => const SliverPadding(padding: EdgeInsets.symmetric(horizontal: 20), sliver: SliverToBoxAdapter(child: SkeletonList(rows: 4))),
      error: (e, st) => SliverToBoxAdapter(child: Center(child: Text('Could not load people: $e'))),
    );
  }

  Widget _buildPersonCard(BuildContext context, PersonLedgerModel ledger, AppColorsExtension colors) {
    final type = ledger.personType.trim();
    final owesYou = ledger.netBalance > 0;
    final noActivity = ledger.totalReceived == 0 && ledger.iOwe == 0 && ledger.owesMe == 0 && ledger.uncertain == 0;

    final Widget trailing;
    if (ledger.netBalance != 0) {
      final tone = owesYou ? colors.income : colors.expense;
      trailing = Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          MoneyText(
            ledger.netBalance.abs(),
            tone: owesYou ? MoneyTone.income : MoneyTone.expense,
            style: TextStyle(color: tone, fontSize: 15, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 2),
          Text(owesYou ? 'Owes you' : 'You owe', style: TextStyle(color: tone, fontSize: 12, fontWeight: FontWeight.w700)),
        ],
      );
    } else {
      trailing = StatusPill(label: noActivity ? 'No balance' : 'Settled', color: noActivity ? colors.textSecondary : colors.primary);
    }

    return AppListRow(
      leading: CircleAvatar(
        radius: 20,
        backgroundColor: colors.primary.withValues(alpha: 0.12),
        child: Text(
          // First letter or digit, so "[SEED] Ali" shows S, not [.
          RegExp(r'[\p{L}\p{N}]', unicode: true).firstMatch(ledger.displayName)?.group(0)?.toUpperCase() ?? '?',
          style: TextStyle(color: colors.primaryDark, fontWeight: FontWeight.w800),
        ),
      ),
      title: ledger.displayName,
      subtitle: type.isEmpty ? null : type[0].toUpperCase() + type.substring(1).toLowerCase(),
      trailing: trailing,
      onTap: () => context.push('/people-money/person/${ledger.personKey}'),
    );
  }
}
