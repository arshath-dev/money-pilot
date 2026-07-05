import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors_extension.dart';

class MoreScreen extends StatelessWidget {
  const MoreScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.appColors.background,
      appBar: AppBar(
        title: Text('More', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 24, color: context.appColors.textPrimary)),
        backgroundColor: context.appColors.background,
        elevation: 0,
        centerTitle: false,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _buildSection(
            context,
            'CORE CONFIGURATION',
            [
              _buildTile(context, 'Accounts', Icons.account_balance_wallet_outlined, () => context.push('/accounts')),
              _buildTile(context, 'Categories', Icons.category_outlined, () => context.push('/categories')),
              _buildTile(context, 'Life Areas', Icons.pie_chart_outline, () => context.push('/life-areas')),
            ],
          ),
          _buildSection(
            context,
            'LIFECYCLE PAYMENTS',
            [
              _buildTile(context, 'Bills', Icons.receipt_long_outlined, () => context.push('/bills')),
              _buildTile(context, 'Subscriptions', Icons.autorenew, () => context.push('/subscriptions')),
              _buildTile(context, 'Pending Money', Icons.hourglass_empty, () => context.push('/pending-payments')),
            ],
          ),
          _buildSection(
            context,
            'ASSETS & FUTURE',
            [
              _buildTile(context, 'Trading', Icons.show_chart, () => context.push('/trading')),
              _buildTile(context, 'Investments', Icons.domain, () => context.push('/investments')),
              _buildTile(context, 'Savings Goals', Icons.flag_outlined, () => context.push('/goals')),
              _buildTile(context, 'Wishlist', Icons.favorite_border, () => context.push('/wishlist')),
              _buildTile(context, 'Purchase Log', Icons.shopping_bag_outlined, () => context.push('/purchase-log')),
            ],
          ),
          _buildSection(
            context,
            'PLANNING',
            [
              _buildTile(context, 'Monthly Money Plan', Icons.data_usage, () => context.push('/monthly-money-plan')),
              _buildTile(context, 'Travel', Icons.flight_takeoff, () => context.push('/travel')),
              _buildTile(context, 'Spending Calendar', Icons.calendar_today, () => context.push('/calendar')),
              _buildTile(context, 'Income Calendar', Icons.calendar_month, () => context.push('/income-calendar')),
              _buildTile(context, 'Cash Audit', Icons.calculate_outlined, () => context.push('/cash-audit')),
            ],
          ),
          _buildSection(
            context,
            'BUSINESS',
            [
              _buildTile(context, 'Business Dashboard', Icons.business_center_outlined, () => context.push('/business')),
              _buildTile(context, 'Clients', Icons.people_outline, () => context.push('/business/clients')),
              _buildTile(context, 'Projects', Icons.assignment_outlined, () => context.push('/business/projects')),
            ],
          ),
          _buildSection(
            context,
            'INTELLIGENCE',
            [
              _buildTile(context, 'Smart Insights', Icons.lightbulb_outline, () => context.push('/insights')),
              _buildTile(context, 'Forecast', Icons.online_prediction, () => context.push('/forecast')),
              _buildTile(context, 'Ask MoneyPilot', Icons.auto_awesome, () => context.push('/ask-moneypilot')),
            ],
          ),
          _buildSection(
            context,
            'SETTINGS & DATA',
            [
              _buildTile(context, 'Settings', Icons.settings_outlined, () => context.push('/settings')),
              _buildTile(context, 'AI Settings', Icons.psychology, () => context.push('/settings/ai')),
            ],
          ),
          const SizedBox(height: 32),
        ],
      ),
    );
  }

  Widget _buildSection(BuildContext context, String title, List<Widget> children) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 8, bottom: 8),
            child: Text(
              title,
              style: TextStyle(
                color: context.appColors.textSecondary,
                fontSize: 12,
                fontWeight: FontWeight.bold,
                letterSpacing: 1.2,
              ),
            ),
          ),
          Container(
            decoration: BoxDecoration(
              color: context.appColors.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: context.appColors.border),
            ),
            child: Column(
              children: children,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTile(BuildContext context, String title, IconData icon, VoidCallback onTap, {bool isDestructive = false}) {
    final color = isDestructive ? context.appColors.expense : context.appColors.textPrimary;
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        child: Row(
          children: [
            Icon(icon, color: isDestructive ? context.appColors.expense : context.appColors.primary, size: 24),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                title,
                style: TextStyle(color: color, fontSize: 16, fontWeight: FontWeight.w500),
              ),
            ),
            Icon(Icons.chevron_right, color: context.appColors.textDisabled, size: 20),
          ],
        ),
      ),
    );
  }
}
