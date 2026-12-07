import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../data/repositories/providers.dart';
import 'package:fluentui_system_icons/fluentui_system_icons.dart';
import 'package:intl/intl.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors_extension.dart';
import '../../../data/models/pending_payment_model.dart';
import '../../../data/models/transaction_model.dart';

import '../../transactions/providers/transactions_provider.dart';
import '../../calendar/providers/spending_calendar_provider.dart';
import '../../forecast/providers/forecast_provider.dart';
import '../../people_money/providers/people_money_provider.dart';
import '../../business/providers/business_analytics_provider.dart';
import '../../dashboard/providers/dashboard_provider.dart';
import '../../analytics/providers/analytics_provider.dart';
import '../widgets/log_payment_dialog.dart';
import 'package:uuid/uuid.dart';
import '../providers/pending_payment_details_provider.dart';
import '../providers/pending_payments_provider.dart';
import '../../../core/widgets/app_feedback.dart';
import '../../notes/widgets/linked_notes_widget.dart';
import '../../../core/utils/currency_formatter.dart';

class PendingPaymentDetailsScreen extends ConsumerWidget {
  final String paymentId;

  const PendingPaymentDetailsScreen({
    super.key,
    required this.paymentId,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stateAsync = ref.watch(pendingPaymentDetailsProvider(paymentId));
    final colors = context.appColors;

    return Scaffold(
      backgroundColor: colors.background,
      appBar: AppBar(
        backgroundColor: colors.surface,
        elevation: 0,
        title: Text('Pending Details', style: TextStyle(color: colors.textPrimary)),
        iconTheme: IconThemeData(color: colors.textPrimary),
        actions: [
          stateAsync.whenOrNull(
            data: (state) => IconButton(
              icon: Icon(
                state.pendingPayment.deletedAt != null ? Icons.restore : Icons.edit, 
                color: colors.primary
              ),
              onPressed: () {
                // Not implementing full edit here, typically would show a dialog
              },
            ),
          ) ?? const SizedBox.shrink(),
          stateAsync.whenOrNull(
            data: (state) {
              if (state.pendingPayment.deletedAt != null) return const SizedBox.shrink();
              return IconButton(
                icon: Icon(Icons.delete_outline, color: colors.expense),
                onPressed: () {
                  _confirmDelete(context, ref, state.pendingPayment, state.payments.isNotEmpty);
                },
              );
            },
          ) ?? const SizedBox.shrink(),
        ],
      ),
      floatingActionButton: stateAsync.whenOrNull(
        data: (state) {
          final p = state.pendingPayment;
          if (p.deletedAt != null || p.status == 'paid') return null;
          return FloatingActionButton.extended(
            onPressed: () async {
              final result = await showDialog<LogPaymentResult>(
                context: context,
                builder: (context) => LogPaymentDialog(pendingPayment: p),
              );

              if (result != null && context.mounted) {
                try {
                  final isReceivable = p.type == 'receivable';
                  final isBusiness = p.linkedClientId != null || p.linkedProjectId != null;
                  
                  final moneyAction = isReceivable 
                      ? (isBusiness ? 'client_payment' : 'normal_income')
                      : (isBusiness ? 'business_expense' : 'normal_expense');

                  final type = isReceivable ? 'income' : 'expense';

                  final txn = TransactionModel(
                    id: const Uuid().v4(),
                    title: isReceivable ? 'Received from ${p.personOrClient}' : 'Paid to ${p.personOrClient}',
                    type: type,
                    amount: result.amount,
                    accountId: result.accountId,
                    date: result.date,
                    moneyAction: moneyAction,
                    lifeArea: isBusiness ? 'Business' : null,
                    linkedClientId: p.linkedClientId,
                    linkedProjectId: p.linkedProjectId,
                    linkedPendingPaymentId: p.id,
                    createdAt: DateTime.now(),
                    updatedAt: DateTime.now(),
                  );

                  final repo = ref.read(transactionRepositoryProvider);
                  await repo.settlePendingPayment(p.id, txn);
                  
                  ref.invalidate(pendingPaymentsProvider);
                  ref.invalidate(pendingPaymentDetailsProvider(p.id));
                  ref.invalidate(transactionsProvider);
                  ref.invalidate(accountsProvider);
                  ref.invalidate(analyticsProvider);
                  ref.invalidate(businessAnalyticsProvider);
                  ref.invalidate(spendingCalendarProvider);
                  ref.invalidate(forecastProvider);
                  ref.invalidate(peopleLedgerProvider);
                  ref.invalidate(peopleMoneySummaryProvider);
                  
                  ref.invalidate(totalBalanceProvider);
                  ref.invalidate(availableBalanceProvider);
                  ref.invalidate(currentMonthSummaryProvider);
                  ref.invalidate(recentTransactionsProvider);
                  ref.invalidate(todaysSpendingProvider);

                  if (context.mounted) {
                    AppFeedback.success(context, title: 'Payment Logged', message: 'The pending amount was updated successfully.');
                  }
                } catch (e) {
                  if (context.mounted) {
                    AppFeedback.error(context, title: 'Could not log payment', message: 'Please check the amount and account, then try again.');
                  }
                }
              }
            },
            backgroundColor: colors.primary,
            foregroundColor: Colors.white,
            icon: const Icon(FluentIcons.money_24_regular),
            label: const Text('Log Payment', style: TextStyle(fontWeight: FontWeight.bold)),
          );
        },
      ),
      body: stateAsync.when(
        skipLoadingOnReload: true,
        data: (state) {
          final p = state.pendingPayment;
          final isReceivable = p.type == 'receivable';
          final isPaid = p.status == 'paid';
          
          return CustomScrollView(
            slivers: [
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Header Card
                      Container(
                        padding: const EdgeInsets.all(24),
                        decoration: BoxDecoration(
                          color: colors.surface,
                          borderRadius: BorderRadius.circular(24),
                          border: Border.all(color: colors.border),
                        ),
                        child: Column(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: colors.background,
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                isReceivable ? FluentIcons.arrow_download_24_filled : FluentIcons.arrow_upload_24_filled,
                                color: isReceivable ? colors.income : colors.expense,
                                size: 32,
                              ),
                            ),
                            const SizedBox(height: 16),
                            Text(
                              p.personOrClient,
                              style: TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                                color: colors.textPrimary,
                              ),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                              decoration: BoxDecoration(
                                color: isPaid 
                                  ? colors.income.withValues(alpha: 0.1) 
                                  : colors.pending.withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: isPaid 
                                    ? colors.income.withValues(alpha: 0.3) 
                                    : colors.pending.withValues(alpha: 0.3),
                                ),
                              ),
                              child: Text(
                                p.status.toUpperCase(),
                                style: TextStyle(
                                  color: isPaid ? colors.income : colors.pending,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            const SizedBox(height: 24),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                              children: [
                                _buildStat(context, 'Original', p.amount),
                                _buildStat(context, 'Remaining', p.amount, 
                                  color: isReceivable ? colors.income : colors.expense),
                              ],
                            ),
                            if (p.note != null && p.note!.isNotEmpty) ...[
                              const SizedBox(height: 16),
                              Text(
                                p.note!,
                                style: TextStyle(color: colors.textSecondary),
                                textAlign: TextAlign.center,
                              ),
                            ],
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),
                      Text(
                        'Payment History',
                        style: TextStyle(
                          color: colors.textPrimary,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 12),
                    ],
                  ),
                ),
              ),
              if (state.payments.isEmpty)
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.all(32.0),
                    child: Center(
                      child: Text(
                        'No payments logged yet.',
                        style: TextStyle(color: colors.textSecondary),
                      ),
                    ),
                  ),
                )
              else
                SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      final txn = state.payments[index];
                      return _buildPaymentHistoryItem(context, txn);
                    },
                    childCount: state.payments.length,
                  ),
                ),

              // Linked Notes
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: LinkedNotesWidget(
                    linkedPendingPaymentId: paymentId,
                    linkedClientId: p.linkedClientId,
                    linkedProjectId: p.linkedProjectId,
                    prefilledType: p.type == 'receivable' ? 'finance' : 'business',
                  ),
                ),
              ),
            ],
          );
        },
        loading: () => Center(child: CircularProgressIndicator(color: colors.primary)),
        error: (err, stack) => Center(
          child: Text('Error: $err', style: TextStyle(color: colors.expense)),
        ),
      ),
    );
  }

  Widget _buildStat(BuildContext context, String label, double amount, {Color? color}) {
    final colors = context.appColors;
    return Column(
      children: [
        Text(label, style: TextStyle(color: colors.textSecondary, fontSize: 13)),
        const SizedBox(height: 4),
        Text(
          CurrencyFormatter.format(amount),
          style: TextStyle(
            color: color ?? colors.textPrimary,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  Widget _buildPaymentHistoryItem(BuildContext context, TransactionModel txn) {
    final colors = context.appColors;
    final isIncome = txn.type == 'income';
    
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: colors.border),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: colors.background,
              shape: BoxShape.circle,
            ),
            child: Icon(
              isIncome ? FluentIcons.arrow_down_24_regular : FluentIcons.arrow_up_24_regular,
              color: isIncome ? colors.income : colors.expense,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isIncome ? 'Payment Received' : 'Payment Made',
                  style: TextStyle(color: colors.textPrimary, fontWeight: FontWeight.bold),
                ),
                Text(
                  DateFormat.yMMMd().format(txn.date),
                  style: TextStyle(color: colors.textSecondary, fontSize: 12),
                ),
              ],
            ),
          ),
          Text(
            CurrencyFormatter.format(txn.amount),
            style: TextStyle(
              color: isIncome ? colors.income : colors.expense,
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
          ),
        ],
      ),
    );
  }

  void _confirmDelete(BuildContext context, WidgetRef ref, PendingPaymentModel p, bool hasHistory) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: context.appColors.surface,
        title: Text(hasHistory ? 'Archive Pending Payment?' : 'Delete Pending Payment?', style: TextStyle(color: context.appColors.textPrimary)),
        content: Text(
          hasHistory 
            ? 'This record has linked payment history. It will be archived instead of permanently deleted to preserve reports.'
            : 'Are you sure you want to delete this pending payment?',
          style: TextStyle(color: context.appColors.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel', style: TextStyle(color: context.appColors.textSecondary)),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context); // close dialog
              if (hasHistory) {
                // Archive
                final archived = p.copyWith(deletedAt: DateTime.now());
                await ref.read(pendingPaymentRepositoryProvider).updatePendingPayment(archived);
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Pending Payment archived')),
                  );
                  context.pop();
                }
              } else {
                // Hard delete
                await ref.read(pendingPaymentRepositoryProvider).deletePendingPayment(p.id);
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Pending Payment deleted')),
                  );
                  context.pop();
                }
              }
            },
            child: Text(hasHistory ? 'Archive' : 'Delete', style: TextStyle(color: context.appColors.expense)),
          ),
        ],
      ),
    );
  }
}
