import 'package:flutter/material.dart';
import '../../../core/widgets/app_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:finance_manager/core/theme/app_colors_extension.dart';
import 'package:fluentui_system_icons/fluentui_system_icons.dart';
import '../../../core/utils/currency_formatter.dart';
import '../providers/pending_payments_provider.dart';
import '../../../data/models/pending_payment_model.dart';
import '../../../core/widgets/money_text.dart';

class PendingPaymentsScreen extends ConsumerStatefulWidget {
  const PendingPaymentsScreen({super.key});

  @override
  ConsumerState<PendingPaymentsScreen> createState() => _PendingPaymentsScreenState();
}

class _PendingPaymentsScreenState extends ConsumerState<PendingPaymentsScreen> {
  String _selectedFilter = 'All';

  final List<String> _filters = [
    'All', 'To Receive', 'Received', 'Unreceived', 'To Pay', 'Paid', 'Unpaid', 'Overdue'
  ];

  @override
  Widget build(BuildContext context) {
    final pendingAsync = ref.watch(pendingPaymentsProvider);

    return Scaffold(
      backgroundColor: context.appColors.background,
      appBar: AppBar(
        title: Text('Pending Money', style: TextStyle(color: context.appColors.textPrimary, fontWeight: FontWeight.bold)),
        backgroundColor: context.appColors.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        actions: [
          IconButton(
            icon: Icon(FluentIcons.add_24_filled, color: context.appColors.primary),
            onPressed: () => context.push('/pending-payments/add'),
          ),
        ],
      ),
      body: pendingAsync.when(
        skipLoadingOnReload: true,
        data: (payments) => _buildBody(context, payments),
        loading: () => const Padding(padding: EdgeInsets.all(20), child: SkeletonList(rows: 4)),
        error: (err, stack) => _buildError(context, err.toString()),
      ),
    );
  }

  Widget _buildError(BuildContext context, String error) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(FluentIcons.error_circle_24_regular, color: context.appColors.budgetOverspent, size: 48),
            const SizedBox(height: 16),
            Text('Oops! Something went wrong.', style: TextStyle(color: context.appColors.textPrimary, fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text(error, textAlign: TextAlign.center, style: TextStyle(color: context.appColors.textSecondary, fontSize: 14)),
          ],
        ),
      ),
    );
  }

  Widget _buildBody(BuildContext context, List<PendingPaymentModel> payments) {
    double totalToReceive = 0;
    double received = 0;
    double stillUnreceived = 0;
    double totalToPay = 0;
    double paid = 0;
    double stillUnpaid = 0;
    double overdue = 0;

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    for (var p in payments) {
      final amt = p.amount;
      final rem = p.remainingAmount ?? p.amount;
      final isSettled = p.status == 'settled';
      
      final dueDateNoTime = DateTime(p.dueDate.year, p.dueDate.month, p.dueDate.day);
      final isOverdue = !isSettled && dueDateNoTime.isBefore(today);
      
      if (p.type == 'receivable') {
        totalToReceive += amt;
        if (isSettled) {
          received += amt;
        } else {
          received += (amt - rem);
          stillUnreceived += rem;
        }
      } else if (p.type == 'payable') {
        totalToPay += amt;
        if (isSettled) {
          paid += amt;
        } else {
          paid += (amt - rem);
          stillUnpaid += rem;
        }
      }
      
      if (isOverdue) {
        overdue += rem;
      }
    }

    final filteredPayments = payments.where((p) {
      final isSettled = p.status == 'settled';
      final dueDateNoTime = DateTime(p.dueDate.year, p.dueDate.month, p.dueDate.day);
      final isOverdue = !isSettled && dueDateNoTime.isBefore(today);

      switch (_selectedFilter) {
        case 'To Receive':
          return p.type == 'receivable';
        case 'Received':
          return p.type == 'receivable' && isSettled;
        case 'Unreceived':
          return p.type == 'receivable' && !isSettled;
        case 'To Pay':
          return p.type == 'payable';
        case 'Paid':
          return p.type == 'payable' && isSettled;
        case 'Unpaid':
          return p.type == 'payable' && !isSettled;
        case 'Overdue':
          return isOverdue;
        case 'All':
        default:
          return true;
      }
    }).toList();

    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            child: Row(
              children: [
                _buildSummaryCard(context, 'Total To Receive', totalToReceive, context.appColors.income, FluentIcons.arrow_download_24_filled),
                const SizedBox(width: 12),
                _buildSummaryCard(context, 'Received', received, context.appColors.income, FluentIcons.checkmark_circle_24_regular),
                const SizedBox(width: 12),
                _buildSummaryCard(context, 'Still Unreceived', stillUnreceived, context.appColors.budgetWarning, FluentIcons.clock_24_regular),
                const SizedBox(width: 12),
                _buildSummaryCard(context, 'Total To Pay', totalToPay, context.appColors.expense, FluentIcons.arrow_upload_24_filled),
                const SizedBox(width: 12),
                _buildSummaryCard(context, 'Paid', paid, context.appColors.expense, FluentIcons.checkmark_circle_24_regular),
                const SizedBox(width: 12),
                _buildSummaryCard(context, 'Still Unpaid', stillUnpaid, context.appColors.budgetWarning, FluentIcons.clock_24_regular),
                const SizedBox(width: 12),
                _buildSummaryCard(context, 'Overdue', overdue, context.appColors.budgetOverspent, FluentIcons.warning_24_filled),
              ],
            ),
          ),
        ),
        
        SliverToBoxAdapter(
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.only(left: 16, right: 16, bottom: 16),
            child: Row(
              children: _filters.map((filter) {
                final isSelected = _selectedFilter == filter;
                return Padding(
                  padding: const EdgeInsets.only(right: 8.0),
                  child: ChoiceChip(
                    label: Text(filter, style: TextStyle(
                      color: isSelected ? context.appColors.surface : context.appColors.textSecondary,
                      fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                    )),
                    selected: isSelected,
                    onSelected: (selected) {
                      if (selected) {
                        setState(() {
                          _selectedFilter = filter;
                        });
                      }
                    },
                    selectedColor: context.appColors.primary,
                    backgroundColor: context.appColors.surface,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                      side: BorderSide(
                        color: isSelected ? Colors.transparent : context.appColors.border,
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
        ),

        if (filteredPayments.isEmpty)
          SliverFillRemaining(
            hasScrollBody: false,
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(FluentIcons.receipt_24_regular, size: 64, color: context.appColors.textSecondary.withValues(alpha: 0.5)),
                  const SizedBox(height: 16),
                  Text(
                    'No payments found.',
                    style: TextStyle(color: context.appColors.textSecondary, fontSize: 16),
                  ),
                ],
              ),
            ),
          )
        else
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            sliver: SliverList(
              delegate: SliverChildBuilderDelegate(
                (context, index) {
                  return _buildPaymentCard(context, filteredPayments[index]);
                },
                childCount: filteredPayments.length,
              ),
            ),
          ),
          
        const SliverPadding(padding: EdgeInsets.only(bottom: 32)),
      ],
    );
  }

  Widget _buildSummaryCard(BuildContext context, String title, double amount, Color color, IconData icon) {
    return Container(
      width: 150,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: context.appColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: context.appColors.border.withValues(alpha: 0.5)),
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color, size: 18),
          ),
          const SizedBox(height: 12),
          Text(title, style: TextStyle(color: context.appColors.textSecondary, fontSize: 13, fontWeight: FontWeight.w500), maxLines: 1, overflow: TextOverflow.ellipsis),
          const SizedBox(height: 4),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: MoneyText(amount,
              style: TextStyle(color: context.appColors.textPrimary, fontSize: 18, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPaymentCard(BuildContext context, PendingPaymentModel payment) {
    final isPayable = payment.type == 'payable';
    final isSettled = payment.status == 'settled';
    
    final color = isPayable ? context.appColors.expense : context.appColors.income;
    final icon = isPayable ? FluentIcons.arrow_up_24_filled : FluentIcons.arrow_down_24_filled;
    
    final remaining = payment.remainingAmount ?? payment.amount;
    final isPartial = remaining > 0 && remaining < payment.amount;
    
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final dueDateNoTime = DateTime(payment.dueDate.year, payment.dueDate.month, payment.dueDate.day);
    final isOverdue = !isSettled && dueDateNoTime.isBefore(today);
    
    final borderColor = isOverdue ? context.appColors.budgetOverspent.withValues(alpha: 0.5) : context.appColors.border;

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => context.push('/pending-payments/${payment.id}'),
          borderRadius: BorderRadius.circular(20),
          splashColor: color.withValues(alpha: 0.1),
          highlightColor: color.withValues(alpha: 0.05),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: context.appColors.surface,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: borderColor),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.02),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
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
                      Text(
                        payment.personOrClient, 
                        style: TextStyle(color: context.appColors.textPrimary, fontWeight: FontWeight.w700, fontSize: 16),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        isPayable ? 'I owe them' : 'They owe me',
                        style: TextStyle(color: context.appColors.textSecondary, fontSize: 13, fontWeight: FontWeight.w500),
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          Icon(
                            FluentIcons.calendar_20_regular, 
                            size: 14, 
                            color: isOverdue ? context.appColors.budgetOverspent : context.appColors.textSecondary,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            'Due: ${DateFormat.yMMMd().format(payment.dueDate)}',
                            style: TextStyle(
                              color: isOverdue ? context.appColors.budgetOverspent : context.appColors.textSecondary, 
                              fontSize: 12,
                              fontWeight: isOverdue ? FontWeight.bold : FontWeight.normal,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    MoneyText(payment.amount,
                      style: TextStyle(
                        color: isPartial || isSettled ? context.appColors.textSecondary : color, 
                        fontWeight: FontWeight.w800, 
                        fontSize: 18,
                        decoration: (isPartial || isSettled) ? TextDecoration.lineThrough : null,
                      ),
                    ),
                    if (isPartial || (isSettled && remaining > 0)) ...[
                      const SizedBox(height: 2),
                      Text(
                        'Rem: ${CurrencyFormatter.format(remaining)}',
                        style: TextStyle(
                          color: isOverdue ? context.appColors.budgetOverspent : color, 
                          fontWeight: FontWeight.bold, 
                          fontSize: 13,
                        ),
                      ),
                    ],
                    const SizedBox(height: 8),
                    if (!isSettled)
                      InkWell(
                        onTap: () => context.push('/pending-payments/${payment.id}'),
                        borderRadius: BorderRadius.circular(12),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: color.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(FluentIcons.edit_16_filled, size: 14, color: color),
                              const SizedBox(width: 4),
                              Text(
                                'Log',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  color: color,
                                ),
                              ),
                            ],
                          ),
                        ),
                      )
                    else
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: context.appColors.income.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(FluentIcons.checkmark_16_filled, size: 14, color: context.appColors.income),
                            const SizedBox(width: 4),
                            Text(
                              'SETTLED',
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                                color: context.appColors.income,
                              ),
                            ),
                          ],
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
