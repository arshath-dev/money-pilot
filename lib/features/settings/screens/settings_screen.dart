import 'package:flutter/material.dart';
import '../../../core/widgets/app_ui.dart';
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
        title: const Text('Settings'),
      ),
      body: Stack(
        children: [
          ListView(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
            children: [
              _buildSafetyWarning(),
              const SizedBox(height: 22),
              
              _buildSectionHeader('Appearance'),
              _buildCard(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            _buildIcon(FluentIcons.paint_brush_20_regular, Colors.purple),
                            const SizedBox(width: 12),
                            Text('Theme',
                                style: TextStyle(color: context.appColors.textPrimary, fontSize: 15, fontWeight: FontWeight.w700)),
                          ],
                        ),
                        const SizedBox(height: 12),
                        AppSegmented<String>(
                          segments: const [
                            AppSegment('system', 'System', icon: FluentIcons.phone_20_regular),
                            AppSegment('light', 'Light', icon: FluentIcons.weather_sunny_20_regular),
                            AppSegment('dark', 'Dark', icon: FluentIcons.weather_moon_20_regular),
                          ],
                          selected: settingsAsync.value?.themeMode ?? 'system',
                          onChanged: (val) => ref.read(appSettingsProvider.notifier).setThemeMode(val),
                        ),
                      ],
                    ),
                  ),
                  _divider(),
                  ListTile(
                    leading: _buildIcon(FluentIcons.money_20_regular, context.appColors.primary),
                    title: Text('Currency', style: TextStyle(color: context.appColors.textPrimary)),
                    subtitle: Text(
                      _currencyLabel(settingsAsync.value?.currencyCode ?? 'INR'),
                      style: TextStyle(color: context.appColors.textSecondary),
                    ),
                    trailing: Icon(FluentIcons.chevron_right_20_regular, color: context.appColors.textSecondary, size: 20),
                    onTap: () => context.push('/settings/currency'),
                  ),
                  _divider(),
                  ListTile(
                    leading: _buildIcon(FluentIcons.currency_dollar_euro_20_regular, context.appColors.transfer),
                    title: Text('Currency converter', style: TextStyle(color: context.appColors.textPrimary)),
                    subtitle: Text('Market rates for any two currencies', style: TextStyle(color: context.appColors.textSecondary)),
                    trailing: Icon(FluentIcons.chevron_right_20_regular, color: context.appColors.textSecondary, size: 20),
                    onTap: () => context.push('/currency-converter'),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              _buildSectionHeader('Privacy & security'),
              _buildCard(
                children: [
                  SwitchListTile(
                    value: isPrivacyMode,
                    onChanged: (val) => ref.read(appSettingsProvider.notifier).togglePrivacyMode(),
                    title: Text('Privacy mode', style: TextStyle(color: context.appColors.textPrimary)),
                    subtitle: Text('Show amounts as ****', style: TextStyle(color: context.appColors.textSecondary)),
                    secondary: _buildIcon(FluentIcons.eye_off_20_regular, Colors.indigo),
                  ),
                  _divider(),
                  ListTile(
                    onTap: () => context.push('/settings/app-lock'),
                    title: Text('App lock PIN', style: TextStyle(color: context.appColors.textPrimary)),
                    subtitle: Text(isPinLocked ? 'On' : 'Off', style: TextStyle(color: isPinLocked ? context.appColors.income : context.appColors.textSecondary)),
                    leading: _buildIcon(FluentIcons.lock_closed_20_regular, Colors.teal),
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
                    color: context.appColors.pending,
                    title: 'Money rules',
                    subtitle: 'Automate transaction categorization',
                    onTap: () => context.push('/settings/money-rules'),
                  ),
                  if (kDebugMode) ...[
                    _divider(),
                    ListTile(
                      leading: _buildIcon(FluentIcons.bug_20_regular, Colors.blueGrey),
                      title: Text('Developer tools', style: TextStyle(color: context.appColors.textPrimary)),
                      subtitle: Text('Debug data seeder', style: TextStyle(color: context.appColors.textSecondary)),
                      trailing: Icon(FluentIcons.chevron_right_20_regular, color: context.appColors.textSecondary, size: 20),
                      onTap: () => context.push('/settings/developer-tools'),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 24),

              _buildSectionHeader('Your data'),
              _buildCard(
                children: [
                  _buildListTile(
                    icon: FluentIcons.heart_pulse_20_regular,
                    color: Colors.pink,
                    title: 'Data health',
                    subtitle: 'Check database consistency and issues',
                    onTap: () => context.push('/settings/data-health'),
                  ),
                  _divider(),
                  _buildListTile(
                    icon: FluentIcons.arrow_sync_20_regular,
                    color: context.appColors.transfer,
                    title: 'Backup and restore',
                    subtitle: 'Manage JSON backups securely',
                    onTap: () => context.push('/settings/backup'),
                  ),
                  _divider(),
                  _buildListTile(
                    icon: FluentIcons.document_arrow_right_20_regular,
                    color: Colors.orange,
                    title: 'Export data',
                    subtitle: 'Export transactions to CSV',
                    onTap: _exportCsv,
                  ),
                  _divider(),
                  _buildListTile(
                    icon: FluentIcons.delete_20_regular,
                    color: context.appColors.expense,
                    title: 'Clear app data',
                    subtitle: 'Safely clear data or factory reset',
                    onTap: () => context.push('/settings/clear-data'),
                  ),
                  _divider(),
                  _buildListTile(
                    icon: FluentIcons.calculator_20_regular,
                    color: Colors.blueGrey,
                    title: 'Recalculate balances',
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
                    leading: _buildIcon(FluentIcons.building_bank_20_regular, context.appColors.primary),
                    title: Text('Default account', style: TextStyle(color: context.appColors.textPrimary)),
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
                    leading: _buildIcon(FluentIcons.info_20_regular, Colors.blueGrey),
                    title: Text('App version', style: TextStyle(color: context.appColors.textPrimary)),
                    subtitle: Text('v1.0.0 (Local-First Edition)', style: TextStyle(color: context.appColors.textSecondary)),
                  ),
                  _divider(),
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
              color: Colors.black.withValues(alpha: 0.35),
              child: Center(
                child: CircularProgressIndicator(color: context.appColors.primary),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildSafetyWarning() {
    final amber = context.appColors.pending;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: amber.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: amber.withValues(alpha: 0.3)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          IconTile(icon: FluentIcons.shield_error_20_regular, color: amber, size: 38, iconSize: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Your data lives only on this phone',
                  style: TextStyle(color: context.appColors.textPrimary, fontSize: 15, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 4),
                Text(
                  'Uninstalling the app or clearing its data deletes it for good. Make a backup regularly.',
                  style: TextStyle(color: context.appColors.textSecondary, fontSize: 13, height: 1.4),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title) => GroupLabel(title);

  Widget _buildCard({required List<Widget> children}) {
    return Material(
      color: context.appColors.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20), side: BorderSide(color: context.appColors.border)),
      clipBehavior: Clip.antiAlias,
      child: Column(children: children),
    );
  }

  Widget _divider() => Divider(color: context.appColors.divider, height: 1, thickness: 1, indent: 68);

  /// 'INR · Indian Rupee (₹)'.
  String _currencyLabel(String code) {
    final info = currencyByCode(code);
    return info == null ? code : '$code · ${info.name} (${info.symbol})';
  }

  Widget _buildIcon(IconData iconData, [Color? color]) {
    return IconTile(icon: iconData, color: color ?? context.appColors.primary, size: 38, iconSize: 20);
  }

  Widget _buildListTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
    Color? color,
  }) {
    return ListTile(
      onTap: onTap,
      leading: _buildIcon(icon, color),
      title: Text(title, style: TextStyle(color: context.appColors.textPrimary, fontWeight: FontWeight.w500)),
      subtitle: Text(subtitle, style: TextStyle(color: context.appColors.textSecondary, fontSize: 13)),
      trailing: Icon(FluentIcons.chevron_right_20_regular, color: context.appColors.textSecondary, size: 20),
    );
  }
}
