import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors_extension.dart';
import '../services/data_management_service.dart';
import '../../dashboard/providers/dashboard_provider.dart';
import '../../transactions/providers/transactions_provider.dart';
import '../providers/settings_provider.dart';
import 'package:finance_manager/core/widgets/app_feedback.dart';

class ClearDataScreen extends ConsumerStatefulWidget {
  const ClearDataScreen({super.key});

  @override
  ConsumerState<ClearDataScreen> createState() => _ClearDataScreenState();
}

class _ClearDataScreenState extends ConsumerState<ClearDataScreen> {
  final TextEditingController _confirmController = TextEditingController();
  bool _isLoading = false;
  
  // Selection States
  bool _selTransactions = false;
  bool _selAccounts = false;
  bool _selCategories = false;
  bool _selLifeAreas = false;
  bool _selBills = false;
  bool _selSubscriptions = false;
  bool _selPending = false;
  bool _selWishlist = false;
  bool _selPurchaseLog = false;
  bool _selGoals = false;
  bool _selBudgets = false;
  bool _selInvestments = false;
  bool _selTravel = false;
  bool _selBusiness = false;
  bool _selCashAudits = false;
  bool _selBackupLogs = false;
  bool _selAppSettings = false;

  // Modifiers
  bool _clearCashAudits = false;
  bool _clearRecurring = false;
  bool _removeBillsTx = false;
  bool _removeSubsTx = false;
  bool _removeWishlistTx = false;
  bool _removeGoalsTx = false;
  bool _removeInvestTx = false;
  bool _removeTravelTx = false;
  bool _removeBusinessTx = false;

  Future<void> _handleSelectiveClear() async {
    final input = _confirmController.text.trim().toUpperCase();
    if (input != 'CLEAR') {
      AppFeedback.info(context, title: 'Info', message: 'Type CLEAR to confirm');
      return;
    }

    final hasSelection = _selTransactions || _selAccounts || _selCategories || _selLifeAreas || _selBills || _selSubscriptions || _selPending || _selWishlist || _selPurchaseLog || _selGoals || _selBudgets || _selInvestments || _selTravel || _selBusiness || _selCashAudits || _selBackupLogs || _selAppSettings;

    if (!hasSelection) {
      AppFeedback.warning(context, title: 'Action required', message: 'Please select at least one data group to clear.');
      return;
    }

    setState(() => _isLoading = true);
    try {
      final dm = ref.read(dataManagementProvider);
      
      if (_selTransactions) await dm.clearTransactions(clearCashAudits: _clearCashAudits, clearRecurring: _clearRecurring);
      if (_selAccounts) await dm.clearAccountsAndLinkedData();
      if (_selCategories) await dm.clearCategories();
      if (_selLifeAreas) await dm.clearLifeAreas();
      if (_selBills) await dm.clearBills(removeLinkedTransactions: _removeBillsTx);
      if (_selSubscriptions) await dm.clearSubscriptions(removeLinkedTransactions: _removeSubsTx);
      if (_selPending) await dm.clearPendingPayments();
      if (_selWishlist) await dm.clearWishlist(removePurchaseTransactions: _removeWishlistTx);
      if (_selPurchaseLog) await dm.clearPurchaseLog();
      if (_selGoals) await dm.clearGoals(removeLinkedTransactions: _removeGoalsTx);
      if (_selBudgets) await dm.clearBudgets();
      if (_selInvestments) await dm.clearInvestments(removeLinkedTransactions: _removeInvestTx);
      if (_selTravel) await dm.clearTravel(removeLinkedTransactions: _removeTravelTx);
      if (_selBusiness) await dm.clearBusinessData(removeLinkedTransactions: _removeBusinessTx);
      if (_selCashAudits) await dm.clearCashAudits();
      if (_selBackupLogs) await dm.clearBackupLogs();
      if (_selAppSettings) await dm.clearAppSettings();

      _invalidateProviders();

      if (mounted) {
        AppFeedback.success(context, title: 'Data cleared', message: 'Selected data was cleared successfully.');
        context.go('/dashboard');
      }
    } catch (e) {
      if (mounted) AppFeedback.error(context, title: 'Action failed', message: e.toString());
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _handleFullReset() async {
    final input = _confirmController.text.trim().toUpperCase();
    if (input != 'RESET') {
      AppFeedback.info(context, title: 'Info', message: 'Type RESET to confirm');
      return;
    }

    setState(() => _isLoading = true);
    try {
      await ref.read(dataManagementProvider).fullReset();
      _invalidateProviders();

      if (mounted) {
        AppFeedback.success(context, title: 'Full reset complete', message: 'MoneyPilot was reset and default settings were recreated.');
        context.go('/dashboard');
      }
    } catch (e) {
      if (mounted) AppFeedback.error(context, title: 'Action failed', message: e.toString());
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _invalidateProviders() {
    ref.invalidate(accountsProvider);
    ref.invalidate(totalBalanceProvider);
    ref.invalidate(availableBalanceProvider);
    ref.invalidate(recentTransactionsProvider);
    ref.invalidate(transactionsProvider);
    ref.invalidate(appSettingsProvider);
    // Ideally we would invalidate all providers mentioned, 
    // but invalidating the root sources forces a refresh.
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.appColors.background,
      appBar: AppBar(
        title: Text('Clear App Data', style: TextStyle(color: context.appColors.textPrimary, fontWeight: FontWeight.bold, fontSize: 18)),
        backgroundColor: context.appColors.surface,
        iconTheme: IconThemeData(color: context.appColors.textPrimary),
      ),
      body: _isLoading 
        ? const Center(child: CircularProgressIndicator()) 
        : SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Choose what data you want to remove. This action cannot be undone.',
                  style: TextStyle(color: context.appColors.textSecondary, fontSize: 14),
                ),
                const SizedBox(height: 24),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: context.appColors.expense.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: context.appColors.expense.withValues(alpha: 0.3)),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.warning_amber_rounded, color: context.appColors.expense),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'This action can permanently remove local data. It is recommended to export a JSON backup before clearing.',
                          style: TextStyle(color: context.appColors.expense, fontSize: 13),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 32),
                
                Text('Selective Clear', style: TextStyle(color: context.appColors.primary, fontSize: 16, fontWeight: FontWeight.bold)),
                const SizedBox(height: 16),
                
                _buildGroupCard(
                  'Transactions',
                  _selTransactions,
                  (val) => setState(() => _selTransactions = val ?? false),
                  children: [
                    _buildSubCheck('Also clear cash audits', _clearCashAudits, (v) => setState(() => _clearCashAudits = v ?? false)),
                    _buildSubCheck('Also clear recurring rules', _clearRecurring, (v) => setState(() => _clearRecurring = v ?? false)),
                  ]
                ),
                _buildGroupCard('Accounts', _selAccounts, (val) => setState(() => _selAccounts = val ?? false)),
                _buildGroupCard('Categories', _selCategories, (val) => setState(() => _selCategories = val ?? false)),
                _buildGroupCard('Life Areas', _selLifeAreas, (val) => setState(() => _selLifeAreas = val ?? false)),
                
                _buildGroupCard(
                  'Bills', 
                  _selBills, 
                  (val) => setState(() => _selBills = val ?? false),
                  children: [_buildSubCheck('Also remove linked transactions', _removeBillsTx, (v) => setState(() => _removeBillsTx = v ?? false))]
                ),
                _buildGroupCard(
                  'Subscriptions', 
                  _selSubscriptions, 
                  (val) => setState(() => _selSubscriptions = val ?? false),
                  children: [_buildSubCheck('Also remove linked transactions', _removeSubsTx, (v) => setState(() => _removeSubsTx = v ?? false))]
                ),
                _buildGroupCard('Pending Money', _selPending, (val) => setState(() => _selPending = val ?? false)),
                _buildGroupCard(
                  'Wishlist', 
                  _selWishlist, 
                  (val) => setState(() => _selWishlist = val ?? false),
                  children: [_buildSubCheck('Also remove purchase transactions', _removeWishlistTx, (v) => setState(() => _removeWishlistTx = v ?? false))]
                ),
                _buildGroupCard('Purchase Log', _selPurchaseLog, (val) => setState(() => _selPurchaseLog = val ?? false)),
                
                _buildGroupCard(
                  'Goals', 
                  _selGoals, 
                  (val) => setState(() => _selGoals = val ?? false),
                  children: [_buildSubCheck('Also remove linked transactions', _removeGoalsTx, (v) => setState(() => _removeGoalsTx = v ?? false))]
                ),
                _buildGroupCard('Budgets', _selBudgets, (val) => setState(() => _selBudgets = val ?? false)),
                
                _buildGroupCard(
                  'Investments', 
                  _selInvestments, 
                  (val) => setState(() => _selInvestments = val ?? false),
                  children: [_buildSubCheck('Also remove linked transactions', _removeInvestTx, (v) => setState(() => _removeInvestTx = v ?? false))]
                ),
                _buildGroupCard(
                  'Travel', 
                  _selTravel, 
                  (val) => setState(() => _selTravel = val ?? false),
                  children: [_buildSubCheck('Also remove linked transactions', _removeTravelTx, (v) => setState(() => _removeTravelTx = v ?? false))]
                ),
                _buildGroupCard(
                  'Business', 
                  _selBusiness, 
                  (val) => setState(() => _selBusiness = val ?? false),
                  children: [_buildSubCheck('Also remove linked transactions', _removeBusinessTx, (v) => setState(() => _removeBusinessTx = v ?? false))]
                ),
                
                _buildGroupCard('Cash Audits', _selCashAudits, (val) => setState(() => _selCashAudits = val ?? false)),
                _buildGroupCard('Backup Logs', _selBackupLogs, (val) => setState(() => _selBackupLogs = val ?? false)),
                _buildGroupCard('App Settings', _selAppSettings, (val) => setState(() => _selAppSettings = val ?? false)),

                const SizedBox(height: 24),
                TextField(
                  controller: _confirmController,
                  decoration: InputDecoration(
                    labelText: 'Type CLEAR for selective, RESET for full',
                    border: const OutlineInputBorder(),
                    focusedBorder: OutlineInputBorder(borderSide: BorderSide(color: context.appColors.primary)),
                  ),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: context.appColors.primary,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    onPressed: _handleSelectiveClear,
                    child: const Text('Clear Selected Data'),
                  ),
                ),
                
                const SizedBox(height: 48),
                Text('Danger Zone', style: TextStyle(color: context.appColors.expense, fontSize: 16, fontWeight: FontWeight.bold)),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: context.appColors.expense,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    onPressed: _handleFullReset,
                    child: const Text('Full Reset'),
                  ),
                ),
                const SizedBox(height: 48),
              ],
            ),
          ),
    );
  }

  Widget _buildGroupCard(String title, bool value, ValueChanged<bool?> onChanged, {List<Widget> children = const []}) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: context.appColors.surface,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        children: [
          CheckboxListTile(
            title: Text(title, style: TextStyle(color: context.appColors.textPrimary)),
            value: value,
            onChanged: onChanged,
            activeColor: context.appColors.primary,
            checkColor: Colors.white,
            controlAffinity: ListTileControlAffinity.leading,
          ),
          if (value && children.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(left: 32.0, bottom: 8.0, right: 16.0),
              child: Column(children: children),
            )
        ],
      ),
    );
  }

  Widget _buildSubCheck(String title, bool value, ValueChanged<bool?> onChanged) {
    return Row(
      children: [
        Checkbox(
          value: value,
          onChanged: onChanged,
          activeColor: context.appColors.primary,
        ),
        Expanded(
          child: Text(title, style: TextStyle(color: context.appColors.textSecondary, fontSize: 13)),
        ),
      ],
    );
  }
}
