import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:finance_manager/core/theme/app_colors_extension.dart';
import '../../../core/utils/currency_formatter.dart';
import '../providers/pending_payments_provider.dart';

import '../../../data/models/pending_payment_model.dart';

class PendingPaymentsScreen extends ConsumerStatefulWidget {
  const PendingPaymentsScreen({super.key});

  @override
  ConsumerState<PendingPaymentsScreen> createState() => _PendingPaymentsScreenState();
}

class _PendingPaymentsScreenState extends ConsumerState<PendingPaymentsScreen> with SingleTickerProviderStateMixin {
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

  @override
  Widget build(BuildContext context) {
    final pendingAsync = ref.watch(pendingPaymentsProvider);

    return Scaffold(
      backgroundColor: context.appColors.background,
      appBar: AppBar(
        title: Text('Pending Money', style: TextStyle(color: context.appColors.textPrimary, fontWeight: FontWeight.bold)),
        backgroundColor: context.appColors.surface,
        actions: [
          IconButton(
            icon: Icon(Icons.add, color: context.appColors.primary),
            onPressed: () => context.push('/pending-payments/add'),
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          labelColor: context.appColors.primary,
          unselectedLabelColor: context.appColors.textSecondary,
          indicatorColor: context.appColors.primary,
          tabs: const [
            Tab(text: 'To Pay'),
            Tab(text: 'To Receive'),
          ],
        ),
      ),
      body: pendingAsync.when(
        data: (payments) {
          final toPay = payments.where((p) => p.type == 'payable').toList();
          final toReceive = payments.where((p) => p.type == 'receivable').toList();

          return TabBarView(
            controller: _tabController,
            children: [
              _buildList(context, toPay, true),
              _buildList(context, toReceive, false),
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(child: Text('Error: $err')),
      ),
    );
  }

  Widget _buildList(BuildContext context, List<PendingPaymentModel> payments, bool isPayable) {
    if (payments.isEmpty) {
      return Center(
        child: Text(
          'No ${isPayable ? 'payable' : 'receivable'} payments found.',
          style: TextStyle(color: context.appColors.textSecondary),
        ),
      );
    }

    final unsettled = payments.where((p) => p.status != 'settled').toList();
    final settled = payments.where((p) => p.status == 'settled').toList();

    return CustomScrollView(
      slivers: [
        if (unsettled.isNotEmpty) ...[
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            sliver: SliverToBoxAdapter(
              child: Text(isPayable ? 'Unpaid' : 'Not Received', style: TextStyle(color: context.appColors.textPrimary, fontSize: 16, fontWeight: FontWeight.bold)),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            sliver: SliverList(
              delegate: SliverChildBuilderDelegate(
                (context, index) => _buildPaymentCard(context, unsettled[index], isPayable),
                childCount: unsettled.length,
              ),
            ),
          ),
        ],
        if (settled.isNotEmpty) ...[
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 24, 16, 8),
            sliver: SliverToBoxAdapter(
              child: Text(isPayable ? 'Paid' : 'Received', style: TextStyle(color: context.appColors.textSecondary, fontSize: 16, fontWeight: FontWeight.bold)),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            sliver: SliverList(
              delegate: SliverChildBuilderDelegate(
                (context, index) => Opacity(
                  opacity: 0.6,
                  child: _buildPaymentCard(context, settled[index], isPayable),
                ),
                childCount: settled.length,
              ),
            ),
          ),
        ],
        const SliverPadding(padding: EdgeInsets.only(bottom: 32)),
      ],
    );
  }

  Widget _buildPaymentCard(BuildContext context, PendingPaymentModel payment, bool isPayable) {
    final color = isPayable ? context.appColors.expense : context.appColors.income;
    final icon = isPayable ? Icons.arrow_outward : Icons.arrow_downward;
    
    final remaining = payment.remainingAmount ?? payment.amount;
    final isPartial = remaining > 0 && remaining < payment.amount;

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: () => context.push('/pending-payments/${payment.id}'),
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: context.appColors.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: context.appColors.border),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: color),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(payment.personOrClient, style: TextStyle(color: context.appColors.textPrimary, fontWeight: FontWeight.bold, fontSize: 16)),
                    const SizedBox(height: 4),
                    Text(
                      isPayable ? 'I owe them' : 'They owe me',
                      style: TextStyle(color: context.appColors.textSecondary, fontSize: 12),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Due: ${DateFormat.yMMMd().format(payment.dueDate)}',
                      style: TextStyle(color: context.appColors.textSecondary, fontSize: 12),
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    CurrencyFormatter.format(payment.amount),
                    style: TextStyle(
                      color: isPartial ? context.appColors.textSecondary : color, 
                      fontWeight: FontWeight.bold, 
                      fontSize: 16,
                      decoration: isPartial ? TextDecoration.lineThrough : null,
                    ),
                  ),
                  if (isPartial) ...[
                    const SizedBox(height: 2),
                    Text(
                      'Remaining: ${CurrencyFormatter.format(remaining)}',
                      style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 12),
                    ),
                  ],
                  const SizedBox(height: 4),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: payment.status == 'settled' 
                          ? context.appColors.income.withValues(alpha: 0.1) 
                          : context.appColors.primary.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      payment.status.toUpperCase(),
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: payment.status == 'settled' 
                            ? context.appColors.income 
                            : context.appColors.primary,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
