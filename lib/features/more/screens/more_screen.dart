import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:fluentui_system_icons/fluentui_system_icons.dart';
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
            'GLOBAL',
            [
              _buildTile(context, 'Search Everywhere', FluentIcons.search_24_regular, () => context.push('/search')),
              _buildTile(context, 'Notes', FluentIcons.note_24_regular, () => context.push('/notes')),
              _buildTile(context, 'Currency Converter', FluentIcons.currency_dollar_euro_24_regular, () => context.push('/currency-converter')),
            ],
          ),
          _buildSection(
            context,
            'CORE CONFIGURATION',
            [
              _buildTile(context, 'Accounts', FluentIcons.wallet_24_regular, () => context.push('/accounts')),
              _buildTile(context, 'Categories', FluentIcons.apps_24_regular, () => context.push('/categories')),
              _buildTile(context, 'Life Areas', FluentIcons.data_pie_24_regular, () => context.push('/life-areas')),
            ],
          ),
          _buildSection(
            context,
            'LIFECYCLE PAYMENTS',
            [
              _buildTile(context, 'Bills', FluentIcons.receipt_24_regular, () => context.push('/bills')),
              _buildTile(context, 'Subscriptions', FluentIcons.arrow_sync_24_regular, () => context.push('/subscriptions')),
              _buildTile(context, 'Pending Money', FluentIcons.timer_24_regular, () => context.push('/pending-payments')),
            ],
          ),
          _buildSection(
            context,
            'ASSETS & FUTURE',
            [
              _buildTile(context, 'Trading', FluentIcons.data_line_24_regular, () => context.push('/trading')),
              _buildTile(context, 'Investments', FluentIcons.building_24_regular, () => context.push('/investments')),
              _buildTile(context, 'Savings Goals', FluentIcons.flag_24_regular, () => context.push('/goals')),
              _buildTile(context, 'Wishlist', FluentIcons.heart_24_regular, () => context.push('/wishlist')),
              _buildTile(context, 'Purchase Log', FluentIcons.shopping_bag_24_regular, () => context.push('/purchase-log')),
            ],
          ),
          _buildSection(
            context,
            'PLANNING',
            [
              _buildTile(context, 'Monthly Money Plan', FluentIcons.data_usage_24_regular, () => context.push('/monthly-money-plan')),
              _buildTile(context, 'Travel', FluentIcons.airplane_take_off_24_regular, () => context.push('/travel')),
              _buildTile(context, 'Spending Calendar', FluentIcons.calendar_ltr_24_regular, () => context.push('/calendar')),
              _buildTile(context, 'Income Calendar', FluentIcons.calendar_month_24_regular, () => context.push('/income-calendar')),
              _buildTile(context, 'People Money', FluentIcons.people_24_regular, () => context.push('/people-money')),
              _buildTile(context, 'Cash Audit', FluentIcons.calculator_24_regular, () => context.push('/cash-audit')),
            ],
          ),
          _buildSection(
            context,
            'BUSINESS',
            [
              _buildTile(context, 'Business Dashboard', FluentIcons.briefcase_24_regular, () => context.push('/business')),
              _buildTile(context, 'Clients', FluentIcons.people_24_regular, () => context.push('/clients')),
              _buildTile(context, 'Projects', FluentIcons.clipboard_task_24_regular, () => context.push('/projects')),
            ],
          ),
          _buildSection(
            context,
            'INTELLIGENCE',
            [
              _buildTile(context, 'Ask MoneyPilot', FluentIcons.sparkle_24_regular, () => context.push('/ask-moneypilot')),
              _buildTile(context, 'Smart Insights', FluentIcons.data_trending_24_regular, () => context.push('/insights')),
              _buildTile(context, 'Forecast', FluentIcons.arrow_trending_lines_24_regular, () => context.push('/forecast')),
              _buildTile(context, 'AI Settings', FluentIcons.brain_circuit_24_regular, () => context.push('/settings/ai')),
            ],
          ),
          _buildSection(
            context,
            'SETTINGS & DATA',
            [
              _buildTile(context, 'Settings', FluentIcons.settings_24_regular, () => context.push('/settings')),
              _buildTile(context, 'Secure Vault', FluentIcons.lock_shield_24_regular, () => context.push('/secure-vault')),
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
