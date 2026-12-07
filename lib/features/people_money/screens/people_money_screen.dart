import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:fluentui_system_icons/fluentui_system_icons.dart';
import '../../../core/theme/app_colors_extension.dart';
import '../../../core/widgets/amount_text.dart';
import '../../../core/utils/currency_formatter.dart';
import '../providers/people_money_provider.dart';

class PeopleMoneyScreen extends ConsumerWidget {
  const PeopleMoneyScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.appColors;
    
    return Scaffold(
      backgroundColor: colors.background,
      appBar: AppBar(
        backgroundColor: colors.surface,
        title: const Text('People Money Ledger', style: TextStyle(fontWeight: FontWeight.bold)),
        actions: [
          IconButton(
            icon: const Icon(FluentIcons.add_24_regular),
            onPressed: () => context.push('/people-money/add'),
            tooltip: 'Add Record',
          ),
        ],
      ),
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(child: _buildSummaryCards(context, ref)),
          SliverToBoxAdapter(child: _buildFilterChips(context, ref)),
          const SliverToBoxAdapter(child: SizedBox(height: 16)),
          _buildPersonLedgerList(context, ref),
          const SliverToBoxAdapter(child: SizedBox(height: 40)),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push('/people-money/add'),
        backgroundColor: colors.primary,
        foregroundColor: Colors.white,
        icon: const Icon(FluentIcons.add_24_regular),
        label: const Text('Add Record'),
      ),
    );
  }

  Widget _buildSummaryCards(BuildContext context, WidgetRef ref) {
    final summaryAsync = ref.watch(peopleMoneySummaryProvider);
    final colors = context.appColors;

    return summaryAsync.when(
      skipLoadingOnReload: true,
      data: (summary) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(child: _buildSummaryCard(context, 'Received This Month', summary.receivedThisMonth, colors.income, colors)),
                  const SizedBox(width: 12),
                  Expanded(child: _buildSummaryCard(context, 'I Owe', summary.iOweTotal, colors.expense, colors)),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(child: _buildSummaryCard(context, 'Owes Me', summary.owesMeTotal, colors.income, colors)),
                  const SizedBox(width: 12),
                  Expanded(child: _buildSummaryCard(context, 'Uncertain', summary.uncertainTotal, colors.budgetWarning, colors)),
                ],
              ),
            ],
          ),
        );
      },
      loading: () => const Center(child: Padding(padding: EdgeInsets.all(32.0), child: CircularProgressIndicator())),
      error: (e, st) => Center(child: Text('Error loading summary: $e')),
    );
  }

  Widget _buildSummaryCard(BuildContext context, String title, double amount, Color valueColor, AppColorsExtension colors) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: colors.border),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: TextStyle(color: colors.textSecondary, fontSize: 13, fontWeight: FontWeight.w500)),
          const SizedBox(height: 8),
          AmountText(amount: amount, style: TextStyle(color: valueColor, fontSize: 20, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  Widget _buildFilterChips(BuildContext context, WidgetRef ref) {
    final currentFilter = ref.watch(peopleMoneyFiltersProvider);
    final filters = ['All', 'Received', 'I owe', 'Owes me', 'Uncertain', 'Family', 'Friends', 'Girlfriend', 'Clients'];
    final colors = context.appColors;

    return SizedBox(
      height: 50,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        itemCount: filters.length,
        itemBuilder: (context, index) {
          final filter = filters[index];
          final isSelected = filter == currentFilter;
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: ChoiceChip(
              label: Text(filter, style: TextStyle(color: isSelected ? Colors.white : colors.textPrimary, fontWeight: isSelected ? FontWeight.bold : FontWeight.normal)),
              selected: isSelected,
              showCheckmark: false,
              selectedColor: Colors.green, // "selected = green pill" per requirements
              backgroundColor: colors.surface, // "unselected = card background"
              side: BorderSide(color: isSelected ? Colors.green : colors.border),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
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
          return SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(32.0),
              child: Center(
                child: Text('No person ledger found.', style: TextStyle(color: colors.textSecondary)),
              ),
            ),
          );
        }

        return SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          sliver: SliverList(
            delegate: SliverChildBuilderDelegate(
              (context, index) {
                final ledger = ledgers[index];
                return _buildPersonCard(context, ledger, colors);
              },
              childCount: ledgers.length,
            ),
          ),
        );
      },
      loading: () => const SliverToBoxAdapter(child: Center(child: CircularProgressIndicator())),
      error: (e, st) => SliverToBoxAdapter(child: Center(child: Text('Error loading ledgers: $e'))),
    );
  }

  Widget _buildPersonCard(BuildContext context, PersonLedgerModel ledger, AppColorsExtension colors) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: colors.border),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: () => context.push('/people-money/person/${ledger.personKey}'),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    CircleAvatar(
                      backgroundColor: colors.primary.withValues(alpha: 0.1),
                      child: Text(
                        ledger.displayName.isNotEmpty ? ledger.displayName[0].toUpperCase() : '?',
                        style: TextStyle(color: colors.primary, fontWeight: FontWeight.bold),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(ledger.displayName, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: colors.textPrimary)),
                          Text(
                            ledger.personType.toUpperCase(),
                            style: TextStyle(color: colors.textSecondary, fontSize: 11, letterSpacing: 0.5, fontWeight: FontWeight.w600),
                          ),
                        ],
                      ),
                    ),
                    Icon(FluentIcons.chevron_right_20_regular, color: colors.textSecondary, size: 20),
                  ],
                ),
                const SizedBox(height: 16),
                Divider(height: 1, color: colors.divider),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    if (ledger.netBalance != 0)
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
                          decoration: BoxDecoration(
                            color: (ledger.netBalance > 0 ? colors.income : colors.expense).withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: (ledger.netBalance > 0 ? colors.income : colors.expense).withValues(alpha: 0.3)),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                ledger.netBalance > 0 ? 'Owes You' : 'You Owe',
                                style: TextStyle(
                                  color: ledger.netBalance > 0 ? colors.income : colors.expense,
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                CurrencyFormatter.format(ledger.netBalance.abs()),
                                style: TextStyle(
                                  color: ledger.netBalance > 0 ? colors.income : colors.expense,
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                      )
                    else if (ledger.totalReceived == 0 && ledger.iOwe == 0 && ledger.owesMe == 0 && ledger.uncertain == 0)
                      Expanded(
                        child: Text(
                          'No active balance',
                          style: TextStyle(color: colors.textSecondary, fontStyle: FontStyle.italic),
                          textAlign: TextAlign.center,
                        ),
                      )
                    else
                      Expanded(
                        child: Text(
                          'Settled',
                          style: TextStyle(color: colors.primary, fontWeight: FontWeight.bold),
                          textAlign: TextAlign.center,
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
