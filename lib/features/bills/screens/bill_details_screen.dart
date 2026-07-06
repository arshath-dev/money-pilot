import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:finance_manager/core/theme/app_colors_extension.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../core/utils/date_formatter.dart';
import '../../../data/models/bill_model.dart';
import '../../../data/models/transaction_model.dart';
import '../../../data/repositories/providers.dart';
import '../providers/bill_details_provider.dart';
import '../../../core/widgets/transaction_card.dart';
import '../../transactions/providers/transactions_display_provider.dart';

class BillDetailsScreen extends ConsumerWidget {
  final String billId;

  const BillDetailsScreen({
    super.key,
    required this.billId,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stateAsync = ref.watch(billDetailsProvider(billId));

    return Scaffold(
      backgroundColor: context.appColors.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text('Bill Details', style: TextStyle(color: context.appColors.textPrimary)),
        iconTheme: IconThemeData(color: context.appColors.textPrimary),
        actions: [
          stateAsync.whenOrNull(
            data: (state) => IconButton(
              icon: Icon(Icons.edit, color: context.appColors.primary),
              onPressed: () {
                _showEditBillDialog(context, state.bill);
              },
            ),
          ) ?? const SizedBox.shrink(),
          stateAsync.whenOrNull(
            data: (state) => IconButton(
              icon: Icon(Icons.delete_outline, color: context.appColors.expense),
              onPressed: () {
                _confirmDelete(context, ref, state.bill, state.transactions.isNotEmpty);
              },
            ),
          ) ?? const SizedBox.shrink(),
        ],
      ),
      body: stateAsync.when(
        loading: () => Center(child: CircularProgressIndicator(color: context.appColors.primary)),
        error: (error, stack) => Center(
          child: Text('Error: $error', style: TextStyle(color: context.appColors.expense)),
        ),
        data: (state) => _buildContent(context, state, ref),
      ),
    );
  }

  Widget _buildContent(BuildContext context, BillDetailsState state, WidgetRef ref) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeader(context, state.bill),
          const SizedBox(height: 32),
          _buildMetricsGrid(context, state),
          const SizedBox(height: 32),
          _buildDetailsList(context, state.bill),
          const SizedBox(height: 24),
          _buildTransactionsList(context, ref, state.transactions),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context, BillModel bill) {
    return Center(
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: context.appColors.surface,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: context.appColors.primary.withValues(alpha: 0.2),
                  blurRadius: 20,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: Icon(
              Icons.receipt_long,
              size: 48,
              color: context.appColors.primary,
            ),
          ),
          const SizedBox(height: 24),
          Text(
            bill.name,
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: context.appColors.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            bill.status.toUpperCase(),
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: _getStatusColor(context, bill.status),
              letterSpacing: 1.2,
            ),
          ),
        ],
      ),
    );
  }

  Color _getStatusColor(BuildContext context, String status) {
    switch (status) {
      case 'paid':
        return context.appColors.income;
      case 'overdue':
        return context.appColors.expense;
      default:
        return context.appColors.budgetWarning;
    }
  }

  Widget _buildMetricsGrid(BuildContext context, BillDetailsState state) {
    return Row(
      children: [
        Expanded(
          child: _buildMetricCard(
            context,
            'Amount',
            CurrencyFormatter.format(state.bill.amount),
            context.appColors.primary,
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: _buildMetricCard(
            context,
            'Total Paid',
            CurrencyFormatter.format(state.totalPaid),
            context.appColors.income,
          ),
        ),
      ],
    );
  }

  Widget _buildMetricCard(BuildContext context, String title, String value, Color color) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: context.appColors.surface,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: context.appColors.textPrimary.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              color: context.appColors.textSecondary,
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              color: color,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailsList(BuildContext context, BillModel bill) {
    return Container(
      decoration: BoxDecoration(
        color: context.appColors.surface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: context.appColors.textPrimary.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          _buildDetailRow(context, 'Frequency', bill.frequency.toUpperCase()),
          const Divider(height: 24),
          _buildDetailRow(context, 'Due Date', DateFormatter.formatTransactionDate(bill.dueDate)),
          const Divider(height: 24),
          _buildDetailRow(context, 'Reminder', bill.reminderEnabled ? 'Enabled' : 'Disabled'),
          const Divider(height: 24),
          _buildDetailRow(context, 'Created', DateFormatter.formatTransactionDate(bill.createdAt)),
        ],
      ),
    );
  }

  Widget _buildDetailRow(BuildContext context, String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 120,
          child: Text(
            label,
            style: TextStyle(
              color: context.appColors.textSecondary,
              fontSize: 14,
            ),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: TextStyle(
              color: context.appColors.textPrimary,
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
            textAlign: TextAlign.right,
          ),
        ),
      ],
    );
  }

  Widget _buildTransactionsList(BuildContext context, WidgetRef ref, List<TransactionModel> transactions) {
    if (transactions.isEmpty) return const SizedBox.shrink();

    final displayDataAsync = ref.watch(transactionsDisplayProvider(transactions));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Payment History',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: context.appColors.textPrimary,
          ),
        ),
        const SizedBox(height: 16),
        displayDataAsync.when(
          data: (displayData) => ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: displayData.length,
            separatorBuilder: (context, index) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final data = displayData[index];
              return TransactionCard(
                data: data,
                onTap: () {
                  context.push('/transactions/${data.id}');
                },
              );
            },
          ),
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (err, _) => const Center(child: Text('Error loading transactions')),
        ),
      ],
    );
  }

  void _showEditBillDialog(BuildContext context, BillModel bill) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
        ),
        child: const Text('Add/Edit Bill not available'),
      ),
    );
  }

  void _confirmDelete(BuildContext context, WidgetRef ref, BillModel bill, bool hasTransactions) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: context.appColors.surface,
        title: Text(hasTransactions ? 'Archive Bill?' : 'Delete Bill?'),
        content: Text(
          hasTransactions
              ? 'This bill has linked payment history. To preserve financial records, it will be archived instead of permanently deleted.'
              : 'Are you sure you want to permanently delete this bill?',
          style: TextStyle(color: context.appColors.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => context.pop(),
            child: Text('Cancel', style: TextStyle(color: context.appColors.textSecondary)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: context.appColors.expense,
            ),
            onPressed: () async {
              final repo = ref.read(billRepositoryProvider);
              if (hasTransactions) {
                // Archive
                await repo.updateBill(bill.copyWith(
                  deletedAt: DateTime.now(),
                  updatedAt: DateTime.now(),
                ));
              } else {
                // Delete
                await repo.deleteBill(bill.id);
              }
              
              if (context.mounted) {
                context.pop(); // close dialog
                context.pop(); // go back
              }
            },
            child: Text(hasTransactions ? 'Archive' : 'Delete', style: TextStyle(color: context.appColors.textPrimary)),
          ),
        ],
      ),
    );
  }
}
