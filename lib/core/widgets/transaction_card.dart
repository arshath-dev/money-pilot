import 'package:flutter/material.dart';
import 'package:fluentui_system_icons/fluentui_system_icons.dart';
import '../../features/transactions/models/transaction_display_data.dart';
import '../theme/app_colors_extension.dart';
import '../theme/app_theme.dart';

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

  IconData _getIconForMoneyAction(String action) {
    switch (action) {
      case 'normal_income': return FluentIcons.arrow_down_24_filled;
      case 'client_payment': return FluentIcons.person_24_filled;
      case 'cash_adjustment_income': return FluentIcons.settings_24_filled;
      case 'normal_expense': return FluentIcons.receipt_24_regular;
      case 'purchase': return FluentIcons.shopping_bag_24_regular;
      case 'business_expense':
      case 'project_expense': return FluentIcons.briefcase_24_filled;
      case 'bill_payment': return FluentIcons.receipt_play_24_regular;
      case 'subscription_payment': return FluentIcons.movies_and_tv_24_regular;
      case 'travel_expense':
      case 'travel_booking': return FluentIcons.airplane_24_filled;
      case 'trading_profit':
      case 'trading_loss':
      case 'trading_charges':
      case 'trading_deposit':
      case 'trading_withdrawal': return FluentIcons.data_area_24_regular;
      case 'investment_deposit':
      case 'investment_withdrawal':
      case 'investment_return': return FluentIcons.data_trending_24_regular;
      case 'goal_contribution':
      case 'goal_withdrawal': return FluentIcons.flag_24_filled;
      case 'normal_transfer': return FluentIcons.arrow_swap_24_filled;
      default:
        if (data.isIncome) return FluentIcons.arrow_down_24_filled;
        if (data.isExpense) return FluentIcons.arrow_up_24_filled;
        return FluentIcons.money_24_regular;
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    
    final Color iconBgColor = data.isIncome 
        ? Colors.green.withValues(alpha: 0.1) 
        : (data.isTransfer ? Colors.blue.withValues(alpha: 0.1) : Colors.red.withValues(alpha: 0.1));
    final Color iconColor = data.isIncome 
        ? Colors.green 
        : (data.isTransfer ? Colors.blue : Colors.red);
    final IconData iconData = _getIconForMoneyAction(data.moneyAction);

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: colors.border),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: iconBgColor,
                shape: BoxShape.circle,
              ),
              child: Icon(iconData, color: iconColor, size: 24),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    data.title,
                    style: context.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: colors.textPrimary,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    data.subtitle,
                    style: TextStyle(color: colors.textSecondary, fontSize: 13, fontWeight: FontWeight.w500),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (data.notePreview != null && data.notePreview!.trim().isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      data.notePreview!,
                      style: TextStyle(color: colors.textDisabled, fontSize: 12),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ]
                ],
              ),
            ),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  isPrivacyMode ? '****' : data.amountText,
                  style: context.amountMedium.copyWith(color: data.amountColor),
                ),
                if (!isPrivacyMode && data.originalAmountText != null)
                  Text(
                    data.originalAmountText!,
                    style: TextStyle(color: colors.textSecondary, fontSize: 11),
                  ),
                const SizedBox(height: 4),
                Text(
                  data.dateText,
                  style: TextStyle(color: colors.textSecondary, fontSize: 12, fontWeight: FontWeight.w500),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
