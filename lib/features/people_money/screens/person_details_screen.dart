import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fluentui_system_icons/fluentui_system_icons.dart';
import 'package:intl/intl.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors_extension.dart';
import '../../../core/widgets/pickers/account_picker_field.dart';
import '../../../data/models/transaction_model.dart';
import '../../../data/models/pending_payment_model.dart';
import '../../../data/repositories/providers.dart';
import '../../transactions/providers/transactions_provider.dart';
import '../../pending/providers/pending_payments_provider.dart';
import '../../dashboard/providers/dashboard_provider.dart';
import '../../calendar/providers/spending_calendar_provider.dart';
import '../../forecast/providers/forecast_provider.dart';
import '../providers/people_money_provider.dart';
import '../services/people_money_service.dart';
import '../../search/providers/global_search_provider.dart';
import '../../../core/widgets/money_text.dart';

class PersonDetailsScreen extends ConsumerStatefulWidget {
  final String personKey;
  const PersonDetailsScreen({super.key, required this.personKey});

  @override
  ConsumerState<PersonDetailsScreen> createState() => _PersonDetailsScreenState();
}

class _PersonDetailsScreenState extends ConsumerState<PersonDetailsScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _invalidateProviders() {
    ref.invalidate(transactionsProvider);
    ref.invalidate(peopleLedgerProvider);
    ref.invalidate(peopleMoneySummaryProvider);
    ref.invalidate(pendingPaymentsProvider);
    ref.invalidate(accountsProvider);
    ref.invalidate(totalBalanceProvider);
    ref.invalidate(spendingCalendarProvider);
    ref.invalidate(forecastProvider);
    // Add additional targets for Dashboard and other screens
    ref.invalidate(recentTransactionsProvider);
    ref.invalidate(currentMonthSummaryProvider);
    ref.invalidate(globalSearchProvider);
    // ref.invalidate(analyticsProvider); 
    // ref.invalidate(cashFlowProvider);
    // ref.invalidate(incomeCalendarProvider);
    // ref.invalidate(insightsProvider);
  }

  Future<void> _deleteTransaction(TransactionModel tx) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete money record?'),
        content: const Text('This will remove this record and update related MoneyPilot screens.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: FilledButton.styleFrom(backgroundColor: context.appColors.expense),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    try {
      await ref.read(transactionRepositoryProvider).deleteTransactionWithBalanceUpdate(tx.id);
      _invalidateProviders();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Money record deleted. Your balance and People Money ledger were updated.')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
      }
    }
  }

  Future<void> _deletePending(PendingPaymentModel pending) async {
    final hasLinks = pending.linkedTransactionId != null;
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(hasLinks ? 'Archive pending record?' : 'Delete pending record?'),
        content: Text(hasLinks 
          ? 'This record has linked transactions. Archiving keeps your history safe.'
          : 'This will remove this record and update related MoneyPilot screens.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: FilledButton.styleFrom(backgroundColor: context.appColors.expense),
            child: Text(hasLinks ? 'Archive' : 'Delete'),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    try {
      if (hasLinks) {
        await ref.read(pendingPaymentRepositoryProvider).updatePendingPayment(pending.copyWith(status: 'cancelled', updatedAt: DateTime.now()));
        _invalidateProviders();
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Pending record archived. Linked transaction history was preserved.')),
          );
        }
      } else {
        await ref.read(pendingPaymentRepositoryProvider).deletePendingPayment(pending.id);
        _invalidateProviders();
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Pending record removed. Your People Money ledger was updated.')),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
      }
    }
  }

  Future<void> _showMarkRepayableDialog(TransactionModel tx) async {
    DateTime? selectedDate;
    final noteController = TextEditingController();

    await showDialog(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: const Text('Mark as Repayable'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: noteController,
                    decoration: const InputDecoration(
                      labelText: 'Note (Optional)',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 16),
                  ListTile(
                    title: Text(selectedDate == null 
                        ? 'Select Due Date (Optional)' 
                        : 'Due: ${DateFormat.yMMMd().format(selectedDate!)}'),
                    trailing: const Icon(FluentIcons.calendar_24_regular),
                    shape: RoundedRectangleBorder(
                      side: BorderSide(color: Colors.grey.shade300),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    onTap: () async {
                      final d = await showDatePicker(
                        context: context,
                        initialDate: DateTime.now(),
                        firstDate: DateTime(2000),
                        lastDate: DateTime(2100),
                      );
                      if (d != null) {
                        setState(() => selectedDate = d);
                      }
                    },
                  )
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: const Text('Cancel'),
                ),
                FilledButton(
                  onPressed: () {
                    ref.read(peopleMoneyServiceProvider).markUncertainAsRepayable(tx, selectedDate, noteController.text);
                    Navigator.pop(ctx);
                  },
                  child: const Text('Confirm'),
                )
              ],
            );
          }
        );
      }
    );
  }

  Future<void> _showLogRepaymentDialog(PendingPaymentModel pending) async {
    DateTime selectedDate = DateTime.now();
    String? accountId;
    final noteController = TextEditingController();
    final amountController = TextEditingController(text: (pending.remainingAmount ?? pending.amount).toStringAsFixed(2));

    await showDialog(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: const Text('Log Repayment'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: amountController,
                      decoration: const InputDecoration(
                        labelText: 'Amount',
                        border: OutlineInputBorder(),
                      ),
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    ),
                    const SizedBox(height: 16),
                    AccountPickerField(
                      selectedAccountId: accountId,
                      onChanged: (val) => setState(() => accountId = val),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: noteController,
                      decoration: const InputDecoration(
                        labelText: 'Note (Optional)',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 16),
                    ListTile(
                      title: Text('Date: ${DateFormat.yMMMd().format(selectedDate)}'),
                      trailing: const Icon(FluentIcons.calendar_24_regular),
                      shape: RoundedRectangleBorder(
                        side: BorderSide(color: Colors.grey.shade300),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      onTap: () async {
                        final d = await showDatePicker(
                          context: context,
                          initialDate: selectedDate,
                          firstDate: DateTime(2000),
                          lastDate: DateTime(2100),
                        );
                        if (d != null) {
                          setState(() => selectedDate = d);
                        }
                      },
                    )
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: const Text('Cancel'),
                ),
                FilledButton(
                  onPressed: () {
                    final amount = double.tryParse(amountController.text);
                    if (amount == null || amount <= 0 || accountId == null) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Please enter valid amount and select an account')),
                      );
                      return;
                    }
                    ref.read(peopleMoneyServiceProvider).logRepayment(
                      pendingPayment: pending,
                      amount: amount,
                      accountId: accountId!,
                      date: selectedDate,
                      note: noteController.text,
                    );
                    _invalidateProviders();
                    Navigator.pop(ctx);
                  },
                  child: const Text('Save Repayment'),
                )
              ],
            );
          }
        );
      }
    );
  }

  Widget _buildSummaryCard(String title, double amount, Color color, AppColorsExtension colors, double width) {
    return Container(
      width: width,
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          )
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Text(
            title, 
            style: TextStyle(color: colors.textSecondary, fontSize: 12, fontWeight: FontWeight.w500), 
            textAlign: TextAlign.center, 
            maxLines: 1, 
            overflow: TextOverflow.ellipsis
          ),
          const SizedBox(height: 4),
          MoneyText(amount,
            style: TextStyle(color: color, fontSize: 14, fontWeight: FontWeight.bold),
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final asyncLedgers = ref.watch(peopleLedgerProvider);
    final screenWidth = MediaQuery.of(context).size.width;
    final cardWidth = (screenWidth - 32 - 16) / 3;

    return asyncLedgers.when(
      skipLoadingOnReload: true,
      data: (ledgers) {
        final ledger = ledgers.firstWhere(
          (l) => l.personKey == widget.personKey,
          orElse: () => PersonLedgerModel(
            personKey: widget.personKey,
            displayName: widget.personKey,
            personType: 'other',
            transactions: [],
            pendingRecords: [],
          ),
        );

        return Scaffold(
          backgroundColor: colors.background,
          body: NestedScrollView(
            headerSliverBuilder: (context, innerBoxIsScrolled) {
              return [
                SliverAppBar(
                  expandedHeight: ledger.netBalance != 0 ? 480 : 400,
                  pinned: true,
                  backgroundColor: colors.primary,
                  iconTheme: const IconThemeData(color: Colors.white),
                  title: Text(
                    ledger.displayName,
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  flexibleSpace: FlexibleSpaceBar(
                    background: Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [colors.primary, colors.primary.withValues(alpha: 0.7)],
                        ),
                      ),
                      child: SafeArea(
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(16, 56, 16, 24),
                          // Shrinks the header a little instead of overflowing
                          // on short screens or with large system text.
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: SizedBox(
                              width: screenWidth - 32,
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                  children: [
                                    CircleAvatar(
                                      radius: 40,
                                      backgroundColor: Colors.white24,
                                      child: Text(
                                        ledger.displayName.isNotEmpty ? ledger.displayName[0].toUpperCase() : '?',
                                        style: const TextStyle(fontSize: 32, color: Colors.white, fontWeight: FontWeight.bold),
                                      ),
                                    ),
                                    const SizedBox(height: 12),
                                    Text(
                                      ledger.displayName,
                                      style: const TextStyle(fontSize: 22, color: Colors.white, fontWeight: FontWeight.bold),
                                      textAlign: TextAlign.center,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    if (ledger.personType != 'other') ...[
                                      const SizedBox(height: 4),
                                      Text(
                                        ledger.personType[0].toUpperCase() + ledger.personType.substring(1),
                                        style: TextStyle(color: Colors.white.withValues(alpha: 0.7), fontSize: 14),
                                      ),
                                    ],
                                    const SizedBox(height: 16),
                                    if (ledger.netBalance != 0) ...[
                                      Container(
                                        width: double.infinity,
                                        padding: const EdgeInsets.symmetric(vertical: 16),
                                        decoration: BoxDecoration(
                                          color: (ledger.netBalance > 0 ? colors.income : colors.expense).withValues(alpha: 0.2),
                                          borderRadius: BorderRadius.circular(16),
                                          border: Border.all(color: (ledger.netBalance > 0 ? colors.income : colors.expense).withValues(alpha: 0.5)),
                                        ),
                                        child: Column(
                                          children: [
                                            Text(
                                              ledger.netBalance > 0 ? 'OWES YOU' : 'YOU OWE',
                                              style: const TextStyle(color: Colors.white70, fontSize: 12, fontWeight: FontWeight.bold, letterSpacing: 1),
                                            ),
                                            const SizedBox(height: 4),
                                            MoneyText(ledger.netBalance.abs(),
                                              style: const TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.bold),
                                            ),
                                          ],
                                        ),
                                      ),
                                      const SizedBox(height: 16),
                                    ],
                                    Wrap(
                                      spacing: 8,
                                      runSpacing: 8,
                                      alignment: WrapAlignment.center,
                                      children: [
                                        _buildSummaryCard('I Owe', ledger.iOwe, colors.expense, colors, cardWidth),
                                        _buildSummaryCard('Owes Me', ledger.owesMe, colors.income, colors, cardWidth),
                                        _buildSummaryCard('Uncertain', ledger.uncertain, Colors.orange, colors, cardWidth),
                                        _buildSummaryCard('Received', ledger.totalReceived, colors.income, colors, cardWidth),
                                        _buildSummaryCard('Given', ledger.totalGiven, colors.expense, colors, cardWidth),
                                        _buildSummaryCard('Repaid', ledger.repaid, colors.primary, colors, cardWidth),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ),
                        ),
                      ),
                    ),
                  ),
                ),
                SliverPersistentHeader(
                  pinned: true,
                  delegate: _SliverAppBarDelegate(
                    TabBar(
                      controller: _tabController,
                      labelColor: colors.primary,
                      unselectedLabelColor: colors.textSecondary,
                      indicatorColor: colors.primary,
                      tabs: const [
                        Tab(text: 'Timeline'),
                        Tab(text: 'Pending Records'),
                      ],
                    ),
                    colors.surface,
                  ),
                ),
              ];
            },
            body: TabBarView(
              controller: _tabController,
              children: [
                // Timeline Tab
                ledger.transactions.isEmpty 
                  ? Center(child: Text('No transactions found', style: TextStyle(color: colors.textSecondary)))
                  : ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: ledger.transactions.length,
                      itemBuilder: (context, index) {
                        final tx = ledger.transactions[index];
                        final isIncome = tx.type == 'income';
                        return Card(
                          margin: const EdgeInsets.only(bottom: 12),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                          color: colors.surface,
                          elevation: 0,
                          child: InkWell(
                            borderRadius: BorderRadius.circular(16),
                            onTap: () => context.push('/transactions/${tx.id}'),
                            child: Padding(
                              padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        tx.title ?? 'No Title',
                                        style: TextStyle(
                                          color: colors.textPrimary,
                                          fontWeight: FontWeight.bold,
                                          fontSize: 16,
                                        ),
                                      ),
                                    ),
                                    MoneyText(tx.amount, sign: isIncome ? '+' : '-',
                                      style: TextStyle(
                                        color: isIncome ? colors.income : colors.expense,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 16,
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    PopupMenuButton<String>(
                                      icon: Icon(FluentIcons.more_vertical_24_regular, color: colors.textSecondary),
                                      padding: EdgeInsets.zero,
                                      onSelected: (value) {
                                        if (value == 'edit') {
                                          context.push('/transactions/edit/${tx.id}');
                                        } else if (value == 'delete') {
                                          _deleteTransaction(tx);
                                        } else if (value == 'view') {
                                          context.push('/transactions/${tx.id}');
                                        }
                                      },
                                      itemBuilder: (context) => [
                                        const PopupMenuItem(value: 'edit', child: Row(children: [Icon(FluentIcons.edit_24_regular, size: 20), SizedBox(width: 8), Text('Edit')])),
                                        PopupMenuItem(value: 'delete', child: Row(children: [Icon(FluentIcons.delete_24_regular, size: 20, color: colors.expense), const SizedBox(width: 8), Text('Delete', style: TextStyle(color: colors.expense))])),
                                        const PopupMenuItem(value: 'view', child: Row(children: [Icon(FluentIcons.open_24_regular, size: 20), SizedBox(width: 8), Text('View Details')])),
                                      ],
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  DateFormat.yMMMd().format(tx.date),
                                  style: TextStyle(color: colors.textSecondary, fontSize: 13),
                                ),
                                if (tx.repaymentStatus == 'uncertain') ...[
                                  const SizedBox(height: 12),
                                  Align(
                                    alignment: Alignment.centerRight,
                                    child: FilledButton.tonalIcon(
                                      onPressed: () => _showMarkRepayableDialog(tx),
                                      icon: const Icon(FluentIcons.checkmark_circle_24_regular, size: 20),
                                      label: const Text('Mark Repayable'),
                                      style: FilledButton.styleFrom(
                                        backgroundColor: Colors.orange.withValues(alpha: 0.1),
                                        foregroundColor: Colors.orange.shade800,
                                      ),
                                    ),
                                  ),
                                ]
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                    ),
                // Pending Tab
                ledger.pendingRecords.isEmpty
                  ? Center(child: Text('No pending records', style: TextStyle(color: colors.textSecondary)))
                  : ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: ledger.pendingRecords.length,
                      itemBuilder: (context, index) {
                        final pending = ledger.pendingRecords[index];
                        final isPayable = pending.type == 'payable';
                        return Card(
                          margin: const EdgeInsets.only(bottom: 12),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                          color: colors.surface,
                          elevation: 0,
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        pending.note ?? pending.personOrClient,
                                        style: TextStyle(
                                          color: colors.textPrimary,
                                          fontWeight: FontWeight.bold,
                                          fontSize: 16,
                                        ),
                                      ),
                                    ),
                                    MoneyText(pending.remainingAmount ?? pending.amount,
                                      style: TextStyle(
                                        color: isPayable ? colors.expense : colors.income,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 16,
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    PopupMenuButton<String>(
                                      icon: Icon(FluentIcons.more_vertical_24_regular, color: colors.textSecondary),
                                      padding: EdgeInsets.zero,
                                      onSelected: (value) {
                                        if (value == 'edit') {
                                          context.push('/pending-payments/edit/${pending.id}');
                                        } else if (value == 'delete') {
                                          _deletePending(pending);
                                        } else if (value == 'view') {
                                          context.push('/pending-payments/${pending.id}');
                                        } else if (value == 'repay') {
                                          _showLogRepaymentDialog(pending);
                                        }
                                      },
                                      itemBuilder: (context) => [
                                        const PopupMenuItem(value: 'edit', child: Row(children: [Icon(FluentIcons.edit_24_regular, size: 20), SizedBox(width: 8), Text('Edit Pending')])),
                                        PopupMenuItem(value: 'delete', child: Row(children: [Icon(FluentIcons.delete_24_regular, size: 20, color: colors.expense), const SizedBox(width: 8), Text('Delete Pending', style: TextStyle(color: colors.expense))])),
                                        const PopupMenuItem(value: 'view', child: Row(children: [Icon(FluentIcons.open_24_regular, size: 20), SizedBox(width: 8), Text('View Details')])),
                                        if (pending.status != 'settled' && pending.status != 'paid')
                                          PopupMenuItem(value: 'repay', child: Row(children: [Icon(FluentIcons.money_hand_24_regular, size: 20, color: colors.primary), const SizedBox(width: 8), Text(isPayable ? 'Log Repayment' : 'Log Payment', style: TextStyle(color: colors.primary))])),
                                      ],
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  'Due: ${DateFormat.yMMMd().format(pending.dueDate)}',
                                  style: TextStyle(color: colors.textSecondary, fontSize: 13),
                                ),
                                if (pending.status != 'settled') ...[
                                  const SizedBox(height: 12),
                                  Align(
                                    alignment: Alignment.centerRight,
                                    child: FilledButton.tonalIcon(
                                      onPressed: () => _showLogRepaymentDialog(pending),
                                      icon: const Icon(FluentIcons.money_hand_24_regular, size: 20),
                                      label: const Text('Log Repayment'),
                                      style: FilledButton.styleFrom(
                                        backgroundColor: colors.primary.withValues(alpha: 0.1),
                                        foregroundColor: colors.primary,
                                      ),
                                    ),
                                  ),
                                ]
                              ],
                            ),
                          ),
                        );
                      },
                    ),
              ],
            ),
          ),
        );
      },
      loading: () => Scaffold(
        backgroundColor: colors.background,
        appBar: AppBar(title: const Text('Loading...'), backgroundColor: colors.surface),
        body: const Center(child: CircularProgressIndicator()),
      ),
      error: (e, st) => Scaffold(
        backgroundColor: colors.background,
        appBar: AppBar(title: const Text('Error'), backgroundColor: colors.surface),
        body: Center(child: Text('Error: $e')),
      ),
    );
  }
}

class _SliverAppBarDelegate extends SliverPersistentHeaderDelegate {
  _SliverAppBarDelegate(this._tabBar, this.backgroundColor);

  final TabBar _tabBar;
  final Color backgroundColor;

  @override
  double get minExtent => _tabBar.preferredSize.height;
  @override
  double get maxExtent => _tabBar.preferredSize.height;

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlapsContent) {
    return Container(
      color: backgroundColor,
      child: _tabBar,
    );
  }

  @override
  bool shouldRebuild(_SliverAppBarDelegate oldDelegate) {
    return false;
  }
}
