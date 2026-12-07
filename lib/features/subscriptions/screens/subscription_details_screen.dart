import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/widgets/transaction_card.dart';
import 'package:go_router/go_router.dart';
import 'package:finance_manager/core/theme/app_colors_extension.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../core/utils/date_formatter.dart';
import '../../../data/models/subscription_model.dart';
import '../../../data/models/transaction_model.dart';
import '../../../data/repositories/providers.dart';
import '../providers/subscription_details_provider.dart';
import '../../transactions/providers/transactions_display_provider.dart';
import '../providers/subscriptions_provider.dart';
import '../../categories/providers/categories_provider.dart';
import '../../notes/widgets/linked_notes_widget.dart';


class SubscriptionDetailsScreen extends ConsumerWidget {
  final String subscriptionId;

  const SubscriptionDetailsScreen({
    super.key,
    required this.subscriptionId,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stateAsync = ref.watch(subscriptionDetailsProvider(subscriptionId));

    return Scaffold(
      backgroundColor: context.appColors.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text('Subscription Details', style: TextStyle(color: context.appColors.textPrimary)),
        iconTheme: IconThemeData(color: context.appColors.textPrimary),
        actions: [
          stateAsync.whenOrNull(
            data: (state) => IconButton(
              icon: Icon(Icons.edit, color: context.appColors.primary),
              onPressed: () {
                context.push('/subscriptions/edit/${state.subscription.id}');
              },
            ),
          ) ?? const SizedBox.shrink(),
          stateAsync.whenOrNull(
            data: (state) => IconButton(
              icon: Icon(Icons.delete_outline, color: context.appColors.expense),
              onPressed: () {
                _confirmDelete(context, ref, state.subscription, state.transactions.isNotEmpty);
              },
            ),
          ) ?? const SizedBox.shrink(),
        ],
      ),
      floatingActionButton: stateAsync.whenOrNull(
        data: (state) {
          final sub = state.subscription;
          if (sub.status != 'active') return null;
          return FloatingActionButton.extended(
            onPressed: () {
              context.push('/add-transaction?type=expense&moneyAction=subscription_payment&linkedSubscriptionId=${sub.id}&amount=${sub.amount}&title=${Uri.encodeComponent(sub.name)}');
            },
            backgroundColor: context.appColors.primary,
            foregroundColor: Colors.white,
            icon: const Icon(Icons.autorenew),
            label: const Text('Renew', style: TextStyle(fontWeight: FontWeight.bold)),
          );
        },
      ),
      body: stateAsync.when(
        skipLoadingOnReload: true,
        loading: () => Center(child: CircularProgressIndicator(color: context.appColors.primary)),
        error: (error, stack) => Center(
          child: Text('Error: $error', style: TextStyle(color: context.appColors.expense)),
        ),
        data: (state) => _buildContent(context, state, ref),
      ),
    );
  }

  Widget _buildContent(BuildContext context, SubscriptionDetailsState state, WidgetRef ref) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeader(context, state.subscription),
          const SizedBox(height: 32),
          _buildMetricsGrid(context, state),
          const SizedBox(height: 32),
          _buildActionButtons(context, ref, state.subscription),
          const SizedBox(height: 32),
          _buildDetailsList(context, ref, state.subscription),
          const SizedBox(height: 32),
          LinkedNotesWidget(
            linkedSubscriptionId: subscriptionId,
            prefilledType: 'finance',
          ),
          const SizedBox(height: 32),
          _buildTransactionsList(context, ref, state.transactions),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context, SubscriptionModel sub) {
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
              Icons.subscriptions,
              size: 48,
              color: context.appColors.primary,
            ),
          ),
          const SizedBox(height: 24),
          Text(
            sub.name,
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: context.appColors.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            sub.status.toUpperCase(),
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: _getStatusColor(context, sub.status),
              letterSpacing: 1.2,
            ),
          ),
        ],
      ),
    );
  }

  Color _getStatusColor(BuildContext context, String status) {
    switch (status) {
      case 'active':
        return context.appColors.income;
      case 'cancelled':
        return context.appColors.expense;
      case 'paused':
        return Colors.orange;
      default:
        return context.appColors.budgetWarning;
    }
  }

  Widget _buildMetricsGrid(BuildContext context, SubscriptionDetailsState state) {
    return Row(
      children: [
        Expanded(
          child: _buildMetricCard(
            context,
            'Amount',
            CurrencyFormatter.format(state.subscription.amount),
            context.appColors.primary,
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: _buildMetricCard(
            context,
            'Lifetime Spend',
            CurrencyFormatter.format(state.lifetimeSpend),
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

  Widget _buildActionButtons(BuildContext context, WidgetRef ref, SubscriptionModel sub) {
    return Wrap(
      spacing: 12,
      runSpacing: 12,
      children: [
        if (sub.status == 'active')
          OutlinedButton.icon(
            onPressed: () => _updateStatus(context, ref, sub, 'paused'),
            icon: const Icon(Icons.pause),
            label: const Text('Pause'),
            style: OutlinedButton.styleFrom(
              foregroundColor: Colors.orange,
              side: const BorderSide(color: Colors.orange),
            ),
          ),
        if (sub.status == 'paused')
          OutlinedButton.icon(
            onPressed: () => _resumeSubscription(context, ref, sub),
            icon: const Icon(Icons.play_arrow),
            label: const Text('Resume'),
            style: OutlinedButton.styleFrom(
              foregroundColor: context.appColors.income,
              side: BorderSide(color: context.appColors.income),
            ),
          ),
        if (sub.status != 'cancelled')
          OutlinedButton.icon(
            onPressed: () => _updateStatus(context, ref, sub, 'cancelled'),
            icon: const Icon(Icons.cancel),
            label: const Text('Cancel Sub'),
            style: OutlinedButton.styleFrom(
              foregroundColor: context.appColors.expense,
              side: BorderSide(color: context.appColors.expense),
            ),
          ),
      ],
    );
  }

  Future<void> _updateStatus(BuildContext context, WidgetRef ref, SubscriptionModel sub, String newStatus) async {
    final repo = ref.read(subscriptionRepositoryProvider);
    final updatedSub = sub.copyWith(
      status: newStatus,
      updatedAt: DateTime.now(),
      cancelledDate: newStatus == 'cancelled' ? DateTime.now() : sub.cancelledDate,
    );
    await repo.updateSubscription(updatedSub);
    ref.invalidate(subscriptionDetailsProvider(sub.id));
    ref.invalidate(subscriptionsProvider);
  }

  Future<void> _resumeSubscription(BuildContext context, WidgetRef ref, SubscriptionModel sub) async {
    DateTime nextDate = sub.nextRenewalDate;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    
    if (nextDate.isBefore(today)) {
      final selectedDate = await showDatePicker(
        context: context,
        initialDate: today,
        firstDate: today,
        lastDate: DateTime(2100),
        helpText: 'Select New Renewal Date',
      );
      if (selectedDate == null) return; // User cancelled
      nextDate = selectedDate;
    }

    final repo = ref.read(subscriptionRepositoryProvider);
    final updatedSub = sub.copyWith(
      status: 'active',
      nextRenewalDate: nextDate,
      updatedAt: DateTime.now(),
    );
    await repo.updateSubscription(updatedSub);
    ref.invalidate(subscriptionDetailsProvider(sub.id));
    ref.invalidate(subscriptionsProvider);
  }

  Widget _buildDetailsList(BuildContext context, WidgetRef ref, SubscriptionModel sub) {
    final categoriesAsync = ref.watch(categoriesProvider);
    String categoryName = 'None';
    if (sub.categoryId != null) {
      categoriesAsync.whenData((cats) {
        final match = cats.where((c) => c.id == sub.categoryId).firstOrNull;
        if (match != null) categoryName = match.name;
      });
    }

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
          _buildDetailRow(context, 'Billing Cycle', sub.billingCycle.toUpperCase()),
          const Divider(height: 24),
          _buildDetailRow(context, 'Next Renewal', DateFormatter.formatTransactionDate(sub.nextRenewalDate)),
          if (sub.startDate != null) ...[
            const Divider(height: 24),
            _buildDetailRow(context, 'Start Date', DateFormatter.formatTransactionDate(sub.startDate!)),
          ],
          if (sub.cancelledDate != null) ...[
            const Divider(height: 24),
            _buildDetailRow(context, 'Cancelled On', DateFormatter.formatTransactionDate(sub.cancelledDate!)),
          ],
          const Divider(height: 24),
          _buildDetailRow(context, 'Category', categoryName),
          if (sub.lifeArea != null) ...[
            const Divider(height: 24),
            _buildDetailRow(context, 'Life Area', sub.lifeArea!),
          ],
          if (sub.needWantType != null) ...[
            const Divider(height: 24),
            _buildDetailRow(context, 'Type', sub.needWantType!),
          ],
          if (sub.note != null && sub.note!.isNotEmpty) ...[
            const Divider(height: 24),
            _buildDetailRow(context, 'Note', sub.note!),
          ],
          const Divider(height: 24),
          _buildDetailRow(context, 'Created', DateFormatter.formatTransactionDate(sub.createdAt)),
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
          skipLoadingOnReload: true,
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


  void _confirmDelete(BuildContext context, WidgetRef ref, SubscriptionModel sub, bool hasTransactions) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: context.appColors.surface,
        title: Text(hasTransactions ? 'Archive Subscription?' : 'Delete Subscription?'),
        content: Text(
          hasTransactions
              ? 'This subscription has linked payment history. To preserve financial records, it will be archived instead of permanently deleted.'
              : 'Are you sure you want to permanently delete this subscription?',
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
              final repo = ref.read(subscriptionRepositoryProvider);
              if (hasTransactions) {
                // Archive
                await repo.updateSubscription(sub.copyWith(
                  deletedAt: DateTime.now(),
                  updatedAt: DateTime.now(),
                ));
              } else {
                // Delete
                await repo.deleteSubscription(sub.id);
              }
              ref.invalidate(subscriptionsProvider);
              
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
