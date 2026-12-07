import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:uuid/uuid.dart';

import 'package:finance_manager/core/theme/app_colors_extension.dart';
import 'package:finance_manager/core/widgets/app_feedback.dart';
import 'package:finance_manager/data/models/account_model.dart';

import 'package:finance_manager/data/repositories/providers.dart';
import '../../dashboard/providers/dashboard_provider.dart';

import '../../../core/constants/account_type.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../core/widgets/app_dropdown_field.dart';

class AddAccountScreen extends ConsumerStatefulWidget {
  final String? accountId;
  final String? initialType;

  const AddAccountScreen({super.key, this.accountId, this.initialType});

  @override
  ConsumerState<AddAccountScreen> createState() => _AddAccountScreenState();
}

class _AddAccountScreenState extends ConsumerState<AddAccountScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _openingBalanceController = TextEditingController();
  
  late String _type;
  int _color = Colors.blue.toARGB32();
  bool _isLoading = false;
  final List<Color> _availableColors = [
    Colors.blue, Colors.red, Colors.green, Colors.orange,
    Colors.purple, Colors.teal, Colors.brown, Colors.blueGrey,
  ];

  @override
  void initState() {
    super.initState();
    _type = AccountType.normalizeType(widget.initialType ?? 'cash');
    if (widget.accountId != null) {
      _loadAccount();
    }
  }

  Future<void> _loadAccount() async {
    setState(() => _isLoading = true);
    try {
      final repo = ref.read(accountRepositoryProvider);
      final account = await repo.getAccountById(widget.accountId!);
      if (account != null) {
        setState(() {
          _nameController.text = account.name;
          _openingBalanceController.text = account.openingBalance.toString();
          _type = AccountType.normalizeType(account.type);
          _color = account.color;
        });
      }
    } catch (e) {
      if (mounted) {
        AppFeedback.error(context, title: 'Error', message: 'Failed to load account details.');
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _openingBalanceController.dispose();
    super.dispose();
  }

  Future<void> _saveAccount() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final repo = ref.read(accountRepositoryProvider);
      
      final openingBalance = double.tryParse(_openingBalanceController.text) ?? 0.0;
      final now = DateTime.now();

      if (widget.accountId == null) {
        // Create new account
        final newAccount = AccountModel(
          id: const Uuid().v4(),
          name: _nameController.text.trim(),
          type: _type,
          icon: 'account_balance_wallet',
          openingBalance: openingBalance,
          currentBalance: openingBalance,
          color: _color,
          createdAt: now,
          updatedAt: now,
        );
        await repo.insertAccount(newAccount);
        if (mounted) {
          AppFeedback.success(context, title: 'Account added', message: 'Your new account is ready to use.');
        }
      } else {
        // Update existing account
        final existingAccount = await repo.getAccountById(widget.accountId!);
        if (existingAccount != null) {
          final updatedAccount = existingAccount.copyWith(
            name: _nameController.text.trim(),
            type: _type,
            openingBalance: openingBalance,
            color: _color,
            updatedAt: now,
          );
          await repo.updateAccount(updatedAccount);
          if (mounted) {
            AppFeedback.success(context, title: 'Account updated', message: 'Your account details were saved.');
          }
        }
      }

      // Invalidate providers
      ref.invalidate(accountsProvider);


      if (mounted) {
        context.pop();
      }
    } catch (e) {
      if (mounted) {
        AppFeedback.error(context, title: 'Error', message: e.toString());
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return Scaffold(
      backgroundColor: colors.background,
      appBar: AppBar(
        title: Text(widget.accountId == null ? 'Add Account' : 'Edit Account', style: TextStyle(color: colors.textPrimary)),
        backgroundColor: colors.surface,
        iconTheme: IconThemeData(color: colors.textPrimary),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    TextFormField(
                      controller: _nameController,
                      style: TextStyle(color: colors.textPrimary),
                      decoration: InputDecoration(
                        labelText: 'Account Name',
                        labelStyle: TextStyle(color: colors.textSecondary),
                        filled: true,
                        fillColor: colors.surface,
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                      ),
                      validator: (value) => value == null || value.trim().isEmpty ? 'Name is required' : null,
                    ),
                    const SizedBox(height: 16),
                    
                    AppDropdownField<String>(
                      initialValue: _type,
                      dropdownColor: colors.surface,
                      style: TextStyle(color: colors.textPrimary),
                      decoration: InputDecoration(
                        labelText: 'Account Type',
                        labelStyle: TextStyle(color: colors.textSecondary),
                        filled: true,
                        fillColor: colors.surface,
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                      ),
                      items: AccountType.allValues.map((type) {
                        return DropdownMenuItem(
                          value: type,
                          child: Text(AccountType.getDisplayName(type)),
                        );
                      }).toList(),
                      onChanged: (val) {
                        if (val != null) setState(() => _type = val);
                      },
                    ),
                    const SizedBox(height: 16),

                    TextFormField(
                      controller: _openingBalanceController,
                      style: TextStyle(color: colors.textPrimary),
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      decoration: InputDecoration(
                        labelText: 'Opening Balance (Optional)',
                        labelStyle: TextStyle(color: colors.textSecondary),
                        filled: true,
                        fillColor: colors.surface,
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                        prefixText: '${CurrencyFormatter.symbol} ',
                        prefixStyle: TextStyle(color: colors.textPrimary),
                      ),
                    ),
                    const SizedBox(height: 24),

                    Text('Color', style: TextStyle(color: colors.textPrimary, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: _availableColors.map((color) {
                        final isSelected = _color == color.toARGB32();
                        return GestureDetector(
                          onTap: () => setState(() => _color = color.toARGB32()),
                          child: Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              color: color,
                              shape: BoxShape.circle,
                              border: isSelected ? Border.all(color: colors.textPrimary, width: 3) : null,
                            ),
                            child: isSelected ? const Icon(Icons.check, color: Colors.white, size: 20) : null,
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 48),

                    ElevatedButton(
                      onPressed: _saveAccount,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: colors.primary,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      child: Text(widget.accountId == null ? 'Save Account' : 'Update Account', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}
