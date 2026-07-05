import 'package:flutter/material.dart';
import '../../../data/models/transaction_model.dart';
import '../theme/app_colors.dart';
import '../utils/currency_formatter.dart';
import '../utils/date_formatter.dart';

class TransactionCard extends StatelessWidget {
  final TransactionModel transaction;
  final String? categoryName;
  final String? accountName;
  final VoidCallback? onTap;

  const TransactionCard({
    super.key,
    required this.transaction,
    this.categoryName,
    this.accountName,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final bool isIncome = transaction.type == 'income';
    final bool isTransfer = transaction.type == 'transfer';
    
    final Color amountColor = isIncome ? AppColors.income : (isTransfer ? AppColors.transfer : AppColors.textPrimary);
    final String prefix = isIncome ? '+' : (isTransfer ? '' : '-');
    final Color iconBgColor = isIncome ? AppColors.income.withValues(alpha: 0.1) : (isTransfer ? AppColors.transfer.withValues(alpha: 0.1) : AppColors.expense.withValues(alpha: 0.1));
    final Color iconColor = isIncome ? AppColors.income : (isTransfer ? AppColors.transfer : AppColors.expense);
    final IconData iconData = isIncome ? Icons.call_received : (isTransfer ? Icons.swap_horiz : Icons.call_made);

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: iconBgColor,
                shape: BoxShape.circle,
              ),
              child: Icon(iconData, color: iconColor, size: 20),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    (transaction.title != null && transaction.title!.isNotEmpty) ? transaction.title! : (categoryName ?? 'Transaction'),
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '$accountName • ${DateFormatter.formatTransactionDate(transaction.date)}',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
            Text(
              '$prefix${CurrencyFormatter.format(transaction.amount)}',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
                color: amountColor,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
