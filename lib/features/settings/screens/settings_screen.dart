import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/services/export_service.dart';
import 'package:fluentui_system_icons/fluentui_system_icons.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter/foundation.dart';
import '../../../core/theme/app_colors_extension.dart';
import '../../../data/services/database_utility_service.dart';
import '../providers/settings_provider.dart';
import '../../dashboard/providers/dashboard_provider.dart';
import 'package:finance_manager/core/widgets/app_feedback.dart';
import '../../../core/currency/currency_catalog.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  bool _isLoading = false;



  Future<void> _exportCsv() async {
    setState(() => _isLoading = true);
    try {
      final exportService = ref.read(exportServiceProvider);
      final path = await exportService.exportTransactionsToCsv();
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('CSV saved successfully to:\n$path'),
            backgroundColor: Colors.green,
            duration: const Duration(seconds: 4),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('CSV Export failed: $e'), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }


  Future<void> _recalculateBalances() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: context.appColors.surfaceLight,
        title: Text('Recalculate Balances', style: TextStyle(color: context.appColors.textPrimary)),
        content: Text(
          'This will reset all account balances and replay every transaction to ensure total accuracy.\n\nAre you sure you want to proceed?',
          style: TextStyle(color: context.appColors.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text('Cancel', style: TextStyle(color: context.appColors.textSecondary)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: context.appColors.primary),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text('Proceed', style: TextStyle(color: context.appColors.textPrimary)),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    setState(() => _isLoading = true);
    try {
      await ref.read(databaseUtilityServiceProvider).recalculateAllAccountBalances();
      // Invalidate providers so UI refreshes
      ref.invalidate(accountsProvider);
      ref.invalidate(totalBalanceProvider);
      ref.invalidate(availableBalanceProvider);
      ref.invalidate(recentTransactionsProvider);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Account balances successfully recalculated.'), backgroundColor: Colors.green),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Recalculation failed: $e'), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }



  @override
  Widget build(BuildContext context) {
    final settingsAsync = ref.watch(appSettingsProvider);
    final isPrivacyMode = settingsAsync.value?.privacyModeEnabled ?? false;
    final isPinLocked = settingsAsync.value?.appLockEnabled ?? false;

    return Scaffold(
      backgroundColor: context.appColors.background,
      appBar: AppBar(
        backgroundColor: context.appColors.background,
        elevation: 0,
        title: Text(
          'Settings',
          style: TextStyle(color: context.appColors.textPrimary, fontWeight: FontWeight.bold),
        ),
        iconTheme: IconThemeData(color: context.appColors.textPrimary),
      ),
      body: Stack(
        children: [
          ListView(
            padding: const EdgeInsets.all(20),
            children: [
              _buildSafetyWarning(),
              const SizedBox(height: 24),
              
              _buildSectionHeader('Appearance'),
              _buildCard(
                children: [
                  ListTile(
                    leading: _buildIcon(FluentIcons.paint_brush_20_regular),
                    title: Text('Theme Mode', style: TextStyle(color: context.appColors.textPrimary)),
                    subtitle: Text('App appearance', style: TextStyle(color: context.appColors.textSecondary)),
                    trailing: DropdownButton<String>(
                      value: settingsAsync.value?.themeMode ?? 'system',
                      underline: const SizedBox(),
                      dropdownColor: context.appColors.surfaceLight,
                      iconEnabledColor: context.appColors.primary,
                      style: TextStyle(color: context.appColors.textPrimary, fontSize: 14),
                      items: const [
                        DropdownMenuItem<String>(value: 'system', child: Text('System Default')),
                        DropdownMenuItem<String>(value: 'light', child: Text('Light Mode')),
                        DropdownMenuItem<String>(value: 'dark', child: Text('Dark Mode')),
                      ],
                      onChanged: (String? val) {
                        if (val != null) {
                          ref.read(appSettingsProvider.notifier).setThemeMode(val);
                        }
                      },
                    ),
                  ),
                  Divider(color: context.appColors.border, height: 1),
                  ListTile(
                    leading: _buildIcon(FluentIcons.money_20_regular),
                    title: Text('Currency', style: TextStyle(color: context.appColors.textPrimary)),
                    subtitle: Text(
                      _currencyLabel(settingsAsync.value?.currencyCode ?? 'INR'),
                      style: TextStyle(color: context.appColors.textSecondary),
                    ),
                    trailing: Icon(FluentIcons.chevron_right_20_regular, color: context.appColors.textSecondary, size: 20),
                    onTap: () => context.push('/settings/currency'),
                  ),
                  Divider(color: context.appColors.border, height: 1),
                  ListTile(
                    leading: _buildIcon(FluentIcons.currency_dollar_euro_20_regular),
                    title: Text('Currency Converter', style: TextStyle(color: context.appColors.textPrimary)),
                    subtitle: Text('Market rates for any two currencies', style: TextStyle(color: context.appColors.textSecondary)),
                    trailing: Icon(FluentIcons.chevron_right_20_regular, color: context.appColors.textSecondary, size: 20),
                    onTap: () => context.push('/currency-converter'),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              _buildSectionHeader('Privacy & Security'),
              _buildCard(
                children: [
                  SwitchListTile(
                    value: isPrivacyMode,
                    onChanged: (val) => ref.read(appSettingsProvider.notifier).togglePrivacyMode(),
                    title: Text('Privacy Mode', style: TextStyle(color: context.appColors.textPrimary)),
                    subtitle: Text('Hide sensitive amounts', style: TextStyle(color: context.appColors.textSecondary)),
                    activeThumbColor: context.appColors.primary,
                    secondary: _buildIcon(FluentIcons.eye_off_20_regular),
                  ),
                  Divider(color: context.appColors.border, height: 1),
                  ListTile(
                    onTap: () => context.push('/settings/app-lock'),
                    title: Text('App Lock PIN', style: TextStyle(color: context.appColors.textPrimary)),
                    subtitle: Text(isPinLocked ? 'Enabled' : 'Disabled', style: TextStyle(color: context.appColors.textSecondary)),
                    leading: _buildIcon(FluentIcons.lock_closed_20_regular),
                    trailing: Icon(FluentIcons.chevron_right_20_regular, color: context.appColors.textSecondary, size: 20),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              _buildSectionHeader('Automation'),
              _buildCard(
                children: [
                  _buildListTile(
                    icon: FluentIcons.bot_20_regular,
                    title: 'Money Rules',
                    subtitle: 'Automate transaction categorization',
                    onTap: () => context.push('/settings/money-rules'),
                  ),
                  if (kDebugMode) ...[
                    Divider(color: context.appColors.border, height: 1),
                    ListTile(
                      leading: _buildIcon(Icons.bug_report),
                      title: Text('Developer Tools', style: TextStyle(color: context.appColors.textPrimary)),
                      subtitle: Text('Debug data seeder', style: TextStyle(color: context.appColors.textSecondary)),
                      trailing: Icon(FluentIcons.chevron_right_20_regular, color: context.appColors.textSecondary, size: 20),
                      onTap: () => context.push('/settings/developer-tools'),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 24),

              _buildSectionHeader('Data Management'),
              _buildCard(
                children: [
                  _buildListTile(
                    icon: FluentIcons.heart_pulse_20_regular,
                    title: 'Data Health',
                    subtitle: 'Check database consistency and issues',
                    onTap: () => context.push('/settings/data-health'),
                  ),
                  Divider(color: context.appColors.border, height: 1),
                  _buildListTile(
                    icon: FluentIcons.arrow_sync_20_regular,
                    title: 'Backup / Restore',
                    subtitle: 'Manage JSON backups securely',
                    onTap: () => context.push('/settings/backup'),
                  ),
                  Divider(color: context.appColors.border, height: 1),
                  _buildListTile(
                    icon: FluentIcons.document_pdf_20_regular,
                    title: 'Export Data',
                    subtitle: 'Export transactions to CSV',
                    onTap: _exportCsv,
                  ),
                  Divider(color: context.appColors.border, height: 1),
                  _buildListTile(
                    icon: FluentIcons.delete_20_regular,
                    title: 'Clear App Data',
                    subtitle: 'Safely clear data or factory reset',
                    onTap: () => context.push('/settings/clear-data'),
                  ),
                  Divider(color: context.appColors.border, height: 1),
                  _buildListTile(
                    icon: FluentIcons.calculator_20_regular,
                    title: 'Recalculate Balances',
                    subtitle: 'Fix sync or balance inconsistencies',
                    onTap: _recalculateBalances,
                  ),
                ],
              ),
              const SizedBox(height: 24),

              _buildSectionHeader('Defaults'),
              _buildCard(
                children: [
                  ListTile(
                    leading: _buildIcon(FluentIcons.building_bank_20_regular),
                    title: Text('Default Account', style: TextStyle(color: context.appColors.textPrimary)),
                    subtitle: Text('Select default account', style: TextStyle(color: context.appColors.textSecondary)),
                    trailing: Icon(FluentIcons.chevron_right_20_regular, color: context.appColors.textSecondary, size: 20),
                    onTap: () {
                       AppFeedback.info(context, title: 'Info', message: 'Default Account selection not available in this version');
                    },
                  ),
                ],
              ),
              const SizedBox(height: 24),

              _buildSectionHeader('About'),
              _buildCard(
                children: [
                  ListTile(
                    leading: _buildIcon(FluentIcons.info_20_regular),
                    title: Text('App Version', style: TextStyle(color: context.appColors.textPrimary)),
                    subtitle: Text('v1.0.0 (Local-First Edition)', style: TextStyle(color: context.appColors.textSecondary)),
                  ),
                  Divider(color: context.appColors.border, height: 1),
                  Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Text(
                      'MoneyPilot is a local-first application. Your financial data never leaves this device unless you explicitly export it. We do not track, share, or sell your data.',
                      style: TextStyle(color: context.appColors.textSecondary, fontSize: 13, height: 1.4),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 32),
            ],
          ),
          if (_isLoading)
            Container(
              color: context.appColors.textPrimary,
              child: Center(
                child: CircularProgressIndicator(color: context.appColors.primary),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildSafetyWarning() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: context.appColors.expense.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: context.appColors.expense.withValues(alpha: 0.3)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(FluentIcons.warning_20_filled, color: context.appColors.expense),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Data Safety Warning',
                  style: TextStyle(color: context.appColors.expense, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 4),
                Text(
                  'Your finance data is stored exclusively on this device. If you uninstall the app or clear app data, your data will be permanently deleted. Please export backups regularly.',
                  style: TextStyle(color: context.appColors.textSecondary, fontSize: 13, height: 1.4),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12, left: 4),
      child: Text(
        title.toUpperCase(),
        style: TextStyle(
          color: context.appColors.textSecondary,
          fontSize: 12,
          fontWeight: FontWeight.bold,
          letterSpacing: 1.0,
        ),
      ),
    );
  }

  Widget _buildCard({required List<Widget> children}) {
    return Container(
      decoration: BoxDecoration(
        color: context.appColors.surfaceLight,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: context.appColors.border),
      ),
      child: Column(
        children: children,
      ),
    );
  }

  /// 'INR · Indian Rupee (₹)'.
  String _currencyLabel(String code) {
    final info = currencyByCode(code);
    return info == null ? code : '$code · ${info.name} (${info.symbol})';
  }

  Widget _buildIcon(IconData iconData) {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: context.appColors.surface,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Icon(iconData, color: context.appColors.primary, size: 20),
    );
  }

  Widget _buildListTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return ListTile(
      onTap: onTap,
      leading: _buildIcon(icon),
      title: Text(title, style: TextStyle(color: context.appColors.textPrimary, fontWeight: FontWeight.w500)),
      subtitle: Text(subtitle, style: TextStyle(color: context.appColors.textSecondary, fontSize: 13)),
      trailing: Icon(FluentIcons.chevron_right_20_regular, color: context.appColors.textSecondary, size: 20),
    );
  }
}
