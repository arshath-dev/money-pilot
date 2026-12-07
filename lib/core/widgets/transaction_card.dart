import 'package:flutter/material.dart';
import 'package:fluentui_system_icons/fluentui_system_icons.dart';
import '../../features/transactions/models/transaction_display_data.dart';
import '../theme/app_colors_extension.dart';
import '../theme/app_theme.dart';
import 'app_ui.dart';
import 'money_text.dart';
import '../utils/currency_formatter.dart';

/// One transaction: a tinted icon tile, title and details, and the amount
/// with its small coloured currency. Drawn as its own card, or as a flat row
/// inside an [AppListGroup] when [grouped].
class TransactionCard extends StatelessWidget {
  final TransactionDisplayData data;
  final VoidCallback? onTap;
  final bool isPrivacyMode;

  /// A flat row for a grouped list (no card of its own).
  final bool grouped;

  /// Show the date under the amount; off where rows sit under a day header.
  final bool showDate;

  const TransactionCard({
    super.key,
    required this.data,
    this.onTap,
    this.isPrivacyMode = false,
    this.grouped = false,
    this.showDate = true,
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
    final Color tone = data.isIncome ? colors.income : (data.isTransfer ? colors.transfer : colors.expense);
    final hasNote = data.notePreview != null && data.notePreview!.trim().isNotEmpty;

    final row = Padding(
      padding: EdgeInsets.symmetric(vertical: grouped ? 12 : 14, horizontal: 14),
      child: Row(
        children: [
          IconTile(icon: _getIconForMoneyAction(data.moneyAction), color: tone, size: 42, iconSize: 21),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  data.title,
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: colors.textPrimary),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 3),
                Text(
                  data.subtitle,
                  style: TextStyle(color: colors.textSecondary, fontSize: 13, fontWeight: FontWeight.w500),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                if (hasNote) ...[
                  const SizedBox(height: 2),
                  Text(
                    data.notePreview!,
                    style: TextStyle(color: colors.textDisabled, fontSize: 12),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              MoneyText(
                data.foreignAmount ?? data.amount,
                sign: data.amountSign,
                currencyCode: data.foreignCurrency,
                tone: data.isExpense ? MoneyTone.expense : MoneyTone.income,
                style: context.amountMedium.copyWith(color: tone, fontSize: 16),
              ),
              // Entered in another currency: the app-currency figure, small.
              if (!isPrivacyMode && data.foreignCurrency != null) ...[
                const SizedBox(height: 2),
                Text(
                  '≈ ${CurrencyFormatter.format(data.amount)}',
                  style: TextStyle(color: colors.textDisabled, fontSize: 11, fontWeight: FontWeight.w600),
                ),
              ],
              if (!isPrivacyMode && data.originalAmountText != null) ...[
                const SizedBox(height: 2),
                Text(
                  data.originalAmountText!,
                  style: TextStyle(color: colors.textDisabled, fontSize: 11, fontWeight: FontWeight.w600),
                ),
              ],
              if (showDate) ...[
                const SizedBox(height: 3),
                Text(
                  data.dateText,
                  style: TextStyle(color: colors.textSecondary, fontSize: 12, fontWeight: FontWeight.w500),
                ),
              ],
            ],
          ),
        ],
      ),
    );

    if (grouped) {
      return InkWell(onTap: onTap, child: row);
    }
    return AppCard(padding: EdgeInsets.zero, radius: 18, onTap: onTap, child: row);
  }
}
