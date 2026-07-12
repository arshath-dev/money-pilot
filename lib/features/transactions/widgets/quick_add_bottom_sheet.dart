import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:fluentui_system_icons/fluentui_system_icons.dart';
import '../../../core/theme/app_colors_extension.dart';

class QuickAddBottomSheet extends StatelessWidget {
  const QuickAddBottomSheet({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return Container(
      decoration: BoxDecoration(
        color: colors.background,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: const EdgeInsets.symmetric(vertical: 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Quick Add',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: colors.textPrimary,
                  ),
                ),
                IconButton(
                  icon: Icon(FluentIcons.dismiss_24_regular, color: colors.textSecondary),
                  onPressed: () => Navigator.pop(context),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          _buildActionItem(
            context,
            icon: FluentIcons.money_hand_24_regular,
            title: 'Normal Expense',
            color: colors.expense,
            onTap: () {
              Navigator.pop(context);
              context.push('/add-transaction?type=expense&moneyAction=normal_expense');
            },
          ),
          _buildActionItem(
            context,
            icon: FluentIcons.money_24_regular,
            title: 'Income',
            color: colors.income,
            onTap: () {
              Navigator.pop(context);
              context.push('/add-transaction?type=income&moneyAction=normal_income');
            },
          ),
          _buildActionItem(
            context,
            icon: FluentIcons.arrow_swap_24_regular,
            title: 'Transfer',
            color: colors.transfer,
            onTap: () {
              Navigator.pop(context);
              context.push('/add-transaction?type=transfer&moneyAction=normal_transfer');
            },
          ),
          _buildActionItem(
            context,
            icon: FluentIcons.people_24_regular,
            title: 'People Money',
            color: colors.primary,
            onTap: () {
              Navigator.pop(context);
              context.push('/people-money/add');
            },
          ),
          _buildActionItem(
            context,
            icon: FluentIcons.movies_and_tv_24_regular,
            title: 'Subscription Payment',
            color: colors.expense,
            onTap: () {
              Navigator.pop(context);
              context.push('/add-transaction?type=expense&moneyAction=subscription_payment');
            },
          ),
          _buildActionItem(
            context,
            icon: FluentIcons.cart_24_regular,
            title: 'Wishlist Purchase',
            color: colors.expense,
            onTap: () {
              Navigator.pop(context);
              context.push('/add-transaction?type=expense&moneyAction=purchase');
            },
          ),
          _buildActionItem(
            context,
            icon: FluentIcons.data_line_24_regular,
            title: 'Trading Entry',
            color: colors.primary,
            onTap: () {
              Navigator.pop(context);
              context.push('/add-transaction?context=trading');
            },
          ),
          _buildActionItem(
            context,
            icon: FluentIcons.briefcase_24_regular,
            title: 'Business Payment',
            color: colors.income,
            onTap: () {
              Navigator.pop(context);
              context.push('/add-transaction?type=income&moneyAction=client_payment&lifeArea=Business');
            },
          ),
          SizedBox(height: MediaQuery.of(context).padding.bottom),
        ],
      ),
    );
  }

  Widget _buildActionItem(
    BuildContext context, {
    required IconData icon,
    required String title,
    required Color color,
    required VoidCallback onTap,
  }) {
    final colors = context.appColors;
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: color, size: 24),
            ),
            const SizedBox(width: 16),
            Text(
              title,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w500,
                color: colors.textPrimary,
              ),
            ),
            const Spacer(),
            Icon(FluentIcons.chevron_right_24_regular, color: colors.textSecondary, size: 20),
          ],
        ),
      ),
    );
  }
}
