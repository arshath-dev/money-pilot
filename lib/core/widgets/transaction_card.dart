import 'package:flutter/material.dart';
import '../../features/transactions/models/transaction_display_data.dart';
import '../theme/app_colors_extension.dart';

class TransactionCard extends StatelessWidget {
  final TransactionDisplayData data;
  final VoidCallback? onTap;
  final bool isPrivacyMode;

  const TransactionCard({
    super.key,
    required this.data,
    this.onTap,
    this.isPrivacyMode = false,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    
    final Color iconBgColor = data.isIncome 
        ? Colors.green.withValues(alpha: 0.1) 
        : (data.isTransfer ? Colors.blue.withValues(alpha: 0.1) : Colors.red.withValues(alpha: 0.1));
    final Color iconColor = data.isIncome 
        ? Colors.green 
        : (data.isTransfer ? Colors.blue : Colors.red);
    final IconData iconData = data.isIncome 
        ? Icons.call_received 
        : (data.isTransfer ? Icons.swap_horiz : Icons.call_made);

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: colors.border),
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
                    data.title,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: colors.textPrimary,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    data.subtitle,
                    style: TextStyle(color: colors.textSecondary, fontSize: 13),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  isPrivacyMode ? '****' : data.amountText,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: data.amountColor,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  data.dateText,
                  style: TextStyle(color: colors.textSecondary, fontSize: 12),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
