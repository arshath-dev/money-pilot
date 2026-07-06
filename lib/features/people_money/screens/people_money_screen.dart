import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:fluentui_system_icons/fluentui_system_icons.dart';
import '../../../core/theme/app_colors_extension.dart';

import '../../../core/widgets/amount_text.dart';
import '../providers/people_money_provider.dart';
import 'package:intl/intl.dart';
import '../../../data/models/transaction_model.dart';
import '../../../data/models/pending_payment_model.dart';
import '../../pending/providers/pending_payments_provider.dart';

class PeopleMoneyScreen extends ConsumerWidget {
  const PeopleMoneyScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.appColors;
    
    return Scaffold(
      backgroundColor: colors.background,
      appBar: AppBar(
        backgroundColor: colors.surface,
        title: const Text('People Money', style: TextStyle(fontWeight: FontWeight.bold)),
        actions: [
          IconButton(
            icon: const Icon(FluentIcons.add_24_regular),
            onPressed: () => context.push('/people-money/add'),
            tooltip: 'Add Received Money',
          ),
        ],
      ),
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(child: _buildSummary(context, ref)),
          SliverToBoxAdapter(child: _buildFilters(context, ref)),
          const SliverToBoxAdapter(child: SizedBox(height: 16)),
          _buildExpectedMoney(context, ref),
          const SliverToBoxAdapter(child: SizedBox(height: 24)),
          _buildReceivedMoneyList(context, ref),
          const SliverToBoxAdapter(child: SizedBox(height: 40)),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push('/people-money/add'),
        backgroundColor: colors.primary,
        foregroundColor: Colors.white,
        icon: const Icon(FluentIcons.add_24_regular),
        label: const Text('Add Received Money'),
      ),
    );
  }

  Widget _buildSummary(BuildContext context, WidgetRef ref) {
    final summaryAsync = ref.watch(peopleMoneySummaryProvider);
    final colors = context.appColors;

    return summaryAsync.when(
      data: (summary) {
        return Container(
          margin: const EdgeInsets.all(16),
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: colors.surface,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: colors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Received This Month', style: TextStyle(color: colors.textSecondary, fontSize: 14)),
              const SizedBox(height: 4),
              AmountText(amount: summary.receivedThisMonth, style: TextStyle(color: colors.income, fontSize: 32, fontWeight: FontWeight.bold)),
              
              const SizedBox(height: 16),
              const Divider(),
              const SizedBox(height: 16),
              
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _buildStatColumn('Client Money', summary.clientMoneyReceived, colors),
                  _buildStatColumn('Travel Splits', summary.travelSplitReceived, colors),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Top Sender', style: TextStyle(color: colors.textSecondary, fontSize: 12)),
                      Text(summary.topSender, style: TextStyle(color: colors.textPrimary, fontSize: 14, fontWeight: FontWeight.bold)),
                    ],
                  ),
                ],
              ),
            ],
          ),
        );
      },
      loading: () => const Center(child: Padding(padding: EdgeInsets.all(32.0), child: CircularProgressIndicator())),
      error: (_, __) => const Center(child: Text('Error loading summary')),
    );
  }

  Widget _buildStatColumn(String label, double amount, AppColorsExtension colors) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: TextStyle(color: colors.textSecondary, fontSize: 12)),
        AmountText(amount: amount, style: TextStyle(color: colors.textPrimary, fontSize: 14, fontWeight: FontWeight.bold)),
      ],
    );
  }

  Widget _buildFilters(BuildContext context, WidgetRef ref) {
    final currentFilter = ref.watch(peopleMoneyFiltersProvider);
    final filters = ['All', 'This Month', 'Friends', 'Family', 'Clients', 'Travel', 'Pending Settlements', 'Gifts / Support'];

    return SizedBox(
      height: 40,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: filters.length,
        itemBuilder: (context, index) {
          final filter = filters[index];
          final isSelected = filter == currentFilter;
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: ChoiceChip(
              label: Text(filter),
              selected: isSelected,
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

  Widget _buildExpectedMoney(BuildContext context, WidgetRef ref) {
    final currentFilter = ref.watch(peopleMoneyFiltersProvider);
    if (currentFilter != 'All' && currentFilter != 'Pending Settlements') return const SliverToBoxAdapter(child: SizedBox());

    final pendingAsync = ref.watch(pendingPaymentsProvider);
    final colors = context.appColors;

    return pendingAsync.when(
      data: (payments) {
        final expected = payments.where((p) => p.type == 'receivable' && (p.remainingAmount ?? 0) > 0).toList();
        if (expected.isEmpty) return const SliverToBoxAdapter(child: SizedBox());

        return SliverMainAxisGroup(
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              sliver: SliverToBoxAdapter(
                child: Text('Expected Still Pending', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: colors.textPrimary)),
              ),
            ),
            SliverList(
              delegate: SliverChildBuilderDelegate(
                (context, index) {
                  final p = expected[index];
                  return _buildPendingTile(context, p);
                },
                childCount: expected.length,
              ),
            ),
          ],
        );
      },
      loading: () => const SliverToBoxAdapter(child: SizedBox()),
      error: (_, __) => const SliverToBoxAdapter(child: SizedBox()),
    );
  }

  Widget _buildPendingTile(BuildContext context, PendingPaymentModel p) {
    final colors = context.appColors;
    
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: colors.border),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: CircleAvatar(
          backgroundColor: colors.income.withValues(alpha: 0.1),
          child: Icon(FluentIcons.clock_24_regular, color: colors.income),
        ),
        title: Text(p.personOrClient, style: TextStyle(fontWeight: FontWeight.bold, color: colors.textPrimary)),
        subtitle: Text('Due: ${DateFormat.yMMMd().format(p.dueDate)}', style: TextStyle(color: colors.textSecondary)),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            AmountText(amount: p.remainingAmount ?? 0, style: TextStyle(fontWeight: FontWeight.bold, color: colors.income, fontSize: 16)),
            Text('Expected', style: TextStyle(color: colors.income, fontSize: 12)),
          ],
        ),
        onTap: () => context.push('/pending-payments/${p.id}'),
      ),
    );
  }

  Widget _buildReceivedMoneyList(BuildContext context, WidgetRef ref) {
    final transactionsAsync = ref.watch(peopleMoneyProvider);
    final colors = context.appColors;

    return transactionsAsync.when(
      data: (transactions) {
        if (transactions.isEmpty) {
          return SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(32.0),
              child: Center(
                child: Text('No received money found.', style: TextStyle(color: colors.textSecondary)),
              ),
            ),
          );
        }

        // Sort by date descending
        final sorted = List<TransactionModel>.from(transactions)..sort((a, b) => b.date.compareTo(a.date));

        return SliverMainAxisGroup(
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              sliver: SliverToBoxAdapter(
                child: Text('Recent Received Money', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: colors.textPrimary)),
              ),
            ),
            SliverList(
              delegate: SliverChildBuilderDelegate(
                (context, index) {
                  final t = sorted[index];
                  return _buildTransactionTile(context, t);
                },
                childCount: sorted.length,
              ),
            ),
          ],
        );
      },
      loading: () => const SliverToBoxAdapter(child: Center(child: CircularProgressIndicator())),
      error: (_, __) => const SliverToBoxAdapter(child: Center(child: Text('Error loading transactions'))),
    );
  }

  Widget _buildTransactionTile(BuildContext context, TransactionModel t) {
    final colors = context.appColors;
    
    IconData icon = FluentIcons.people_24_regular;
    if (t.moneyAction == 'client_payment') icon = FluentIcons.briefcase_24_regular;
    if (t.moneyAction == 'travel_split_received') icon = FluentIcons.airplane_24_regular;
    if (t.receivedFromType == 'family') icon = FluentIcons.home_24_regular;
    if (t.receivedFromType == 'gift' || t.moneyAction == 'gift') icon = FluentIcons.gift_24_regular;
    if (t.receivedFromType == 'repayment') icon = FluentIcons.arrow_hook_down_left_24_regular;

    String title = t.receivedFromName ?? 'Unknown Person';
    if (t.linkedClientId != null && (t.receivedFromName == null || t.receivedFromName!.isEmpty)) {
      title = 'Client Payment';
    } else if (t.linkedTravelId != null && (t.receivedFromName == null || t.receivedFromName!.isEmpty)) {
      title = 'Travel Split';
    }
    
    String subtitle = t.moneyAction.replaceAll('_', ' ').toUpperCase();
    if (t.linkedPendingPaymentId != null) {
      subtitle += ' • Settled';
    }
    
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: colors.border),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: CircleAvatar(
          backgroundColor: colors.income.withValues(alpha: 0.1),
          child: Icon(icon, color: colors.income),
        ),
        title: Text(title, style: TextStyle(fontWeight: FontWeight.bold, color: colors.textPrimary)),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(subtitle, style: TextStyle(color: colors.textSecondary, fontSize: 12)),
            Text(DateFormat.yMMMd().format(t.date), style: TextStyle(color: colors.textSecondary, fontSize: 12)),
          ],
        ),
        trailing: AmountText(amount: t.amount, style: TextStyle(fontWeight: FontWeight.bold, color: colors.income, fontSize: 16)),
        onTap: () => context.push('/transactions/${t.id}'),
      ),
    );
  }
}
