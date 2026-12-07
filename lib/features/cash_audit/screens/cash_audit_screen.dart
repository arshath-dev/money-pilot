import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import 'package:finance_manager/core/theme/app_colors_extension.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../core/utils/safe_first.dart';
import '../../dashboard/providers/dashboard_provider.dart';
import '../providers/cash_audits_provider.dart';
import '../../../data/models/cash_audit_model.dart';
import '../../../data/models/transaction_model.dart';
import '../../../data/models/account_model.dart';
import '../../../data/repositories/providers.dart';
import 'package:intl/intl.dart';
import 'package:finance_manager/core/widgets/app_feedback.dart';
import '../../../core/widgets/app_dropdown_field.dart';

class CashAuditScreen extends ConsumerStatefulWidget {
  const CashAuditScreen({super.key});

  @override
  ConsumerState<CashAuditScreen> createState() => _CashAuditScreenState();
}

class _CashAuditScreenState extends ConsumerState<CashAuditScreen> {
  final _amountController = TextEditingController();
  String? _selectedAccountId;

  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }

  Future<void> _submitAudit(double expectedBalance) async {
    final actual = double.tryParse(_amountController.text);
    if (actual == null || _selectedAccountId == null) return;

    final difference = actual - expectedBalance;
    final accountRepo = ref.read(accountRepositoryProvider);
    final transactionRepo = ref.read(transactionRepositoryProvider);
    final auditRepo = ref.read(cashAuditRepositoryProvider);

    String? linkedTxId;

    if (difference != 0) {
      final txId = const Uuid().v4();
      linkedTxId = txId;
      final tx = TransactionModel(
        id: txId,
        title: 'Cash Audit Adjustment',
        amount: difference.abs(),
        type: difference > 0 ? 'income' : 'expense',
        moneyAction: difference > 0 ? 'audit_discovery' : 'audit_loss',
        accountId: _selectedAccountId!,
        categoryId: 'audit', 
        date: DateTime.now(),
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );
      await transactionRepo.insertTransaction(tx);

      final account = await accountRepo.getAccountById(_selectedAccountId!);
      if (account != null) {
        await accountRepo.updateAccount(account.copyWith(currentBalance: actual));
      }
    }

    final audit = CashAuditModel(
      id: const Uuid().v4(),
      accountId: _selectedAccountId!,
      auditDate: DateTime.now(),
      expectedCash: expectedBalance,
      actualCash: actual,
      difference: difference,
      linkedTransactionId: linkedTxId,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );

    await auditRepo.addCashAudit(audit);
    ref.invalidate(cashAuditsProvider);
    ref.invalidate(accountsProvider);
    ref.invalidate(totalBalanceProvider);

    if (mounted) {
      AppFeedback.success(context, title: 'Cash audit saved', message: 'Your cash balance check was recorded.');
      _amountController.clear();
      setState(() {
        _selectedAccountId = null;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final accountsAsync = ref.watch(accountsProvider);
    final auditsAsync = ref.watch(cashAuditsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Cash Audit', style: TextStyle(fontWeight: FontWeight.w600))),
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: accountsAsync.when(
                skipLoadingOnReload: true,
                data: (accounts) {
                  final cashAccounts = accounts.where((a) => a.type.toLowerCase() == 'cash').toList();
                  if (cashAccounts.isEmpty) {
                    return const Center(child: Text('No Cash accounts found to audit.'));
                  }

                  AccountModel? selectedAccount;
                  if (_selectedAccountId != null) {
                     selectedAccount = safeFirstWhere(cashAccounts, (a) => a.id == _selectedAccountId);
                  }

                  return Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: context.appColors.surface,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: context.appColors.border),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        AppDropdownField<String>(
                          decoration: const InputDecoration(labelText: 'Select Cash Account'),
                          key: ValueKey('_selectedAccountId-$_selectedAccountId'), // re-key: initialValue is read once
                          initialValue: _selectedAccountId,
                          items: cashAccounts.map((a) {
                            return DropdownMenuItem(value: a.id, child: Text(a.name));
                          }).toList(),
                          onChanged: (val) => setState(() { _selectedAccountId = val; _amountController.clear(); }),
                        ),
                        if (selectedAccount != null) ...[
                          const SizedBox(height: 16),
                          Text('Expected Balance: ', style: TextStyle(color: context.appColors.textSecondary)),
                          const SizedBox(height: 16),
                          TextField(
                            controller: _amountController,
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(
                              labelText: 'Actual Physical Cash',
                              border: OutlineInputBorder(),
                            ),
                          ),
                          const SizedBox(height: 16),
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(backgroundColor: context.appColors.primary),
                              onPressed: () => _submitAudit(selectedAccount!.currentBalance),
                              child: const Text('Audit Now', style: TextStyle(color: Colors.white)),
                            ),
                          ),
                        ]
                      ],
                    ),
                  );
                },
                loading: () => const CircularProgressIndicator(),
                error: (e, _) => Text('Error: $e'),
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.all(16),
            sliver: SliverToBoxAdapter(
              child: Text('Past Audits', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
            ),
          ),
          auditsAsync.when(
            skipLoadingOnReload: true,
            data: (audits) {
              if (audits.isEmpty) {
                return SliverToBoxAdapter(child: Center(child: Text('No past audits.', style: TextStyle(color: context.appColors.textSecondary))));
              }
              return SliverList(
                delegate: SliverChildBuilderDelegate(
                  (context, index) {
                    final a = audits[index];
                    final isMissing = a.difference < 0;
                    final isExtra = a.difference > 0;
                    return ListTile(
                      title: Text(DateFormat('MMM dd, yyyy - hh:mm a').format(a.auditDate)),
                      subtitle: Text('Expected: ${CurrencyFormatter.format(a.expectedCash)} | Actual: ${CurrencyFormatter.format(a.actualCash)}'),
                      trailing: Text(
                        isMissing ? '' : (isExtra ? '+' : 'Matched'),
                        style: TextStyle(
                          color: isMissing ? context.appColors.expense : (isExtra ? context.appColors.income : context.appColors.textSecondary),
                          fontWeight: FontWeight.bold
                        ),
                      ),
                    );
                  },
                  childCount: audits.length,
                ),
              );
            },
            loading: () => const SliverToBoxAdapter(child: Center(child: CircularProgressIndicator())),
            error: (e, _) => SliverToBoxAdapter(child: Text('Error: $e')),
          ),
        ],
      ),
    );
  }
}
