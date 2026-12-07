import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:fluentui_system_icons/fluentui_system_icons.dart';
import 'package:uuid/uuid.dart';

import '../services/smart_transaction_suggestion_service.dart';
import '../models/transaction_suggestion_model.dart';
import '../../../core/theme/app_colors_extension.dart';
import '../../../core/widgets/amount_input.dart';
import '../../../core/widgets/pickers/account_picker_field.dart';
import '../../../core/widgets/pickers/category_picker_field.dart';
import '../../../core/widgets/pickers/life_area_picker_field.dart';
import '../../../core/widgets/pickers/investment_picker_field.dart';
import '../../../core/widgets/pickers/travel_picker_field.dart';
import '../../../core/widgets/pickers/client_picker_field.dart';
import '../../../core/widgets/pickers/project_picker_field.dart';
import '../../../core/widgets/pickers/bill_picker_field.dart';
import '../../../core/widgets/pickers/subscription_picker_field.dart';
import '../../../core/widgets/pickers/goal_picker_field.dart';
import '../../../core/widgets/pickers/pending_payment_picker_field.dart';

import '../../../data/models/transaction_model.dart';
import '../../../data/repositories/providers.dart';

// Providers for invalidation
import '../../dashboard/providers/dashboard_provider.dart';
import '../../transactions/providers/transactions_provider.dart';
import '../../bills/providers/bills_provider.dart';
import '../../subscriptions/providers/subscriptions_provider.dart';
import '../../pending/providers/pending_payments_provider.dart';
import '../../wishlist/providers/wishlist_provider.dart';
import '../../goals/providers/goals_provider.dart';
import '../../investments/providers/investments_provider.dart';
import '../../business/providers/clients_provider.dart';
import '../../business/providers/projects_provider.dart';
import '../../cash_audit/providers/cash_audits_provider.dart';
import '../../people_money/providers/people_money_provider.dart';

import '../../calendar/providers/spending_calendar_provider.dart';
import '../../forecast/providers/forecast_provider.dart';
import '../../analytics/providers/analytics_provider.dart';
import '../../business/providers/business_analytics_provider.dart';
import '../../trading/providers/trading_provider.dart';
import '../../search/providers/global_search_provider.dart';
import '../models/money_action_config.dart';
import '../widgets/action_picker_bottom_sheet.dart';
import 'smart_add_dialog.dart';
import '../../voice/widgets/voice_transaction_dialog.dart';
import 'package:finance_manager/core/widgets/app_feedback.dart';
import '../../../core/utils/currency_formatter.dart';

class AddTransactionScreen extends ConsumerStatefulWidget {
  final String? transactionIdToEdit;
  final String? transactionIdToDuplicate;
  final String? initialMoneyAction;
  final String? initialType;
  final String? initialContext;
  final String? initialAccountId;
  final String? initialToAccountId;
  final String? initialCategoryId;
  final double? initialAmount;
  final String? initialTitle;
  final String? initialNote;
  final String? initialLifeArea;
  final String? linkedBillId;
  final String? linkedSubscriptionId;
  final String? linkedInvestmentId;
  final String? linkedWishlistId;
  final String? linkedPendingPaymentId;
  final String? linkedTravelId;
  final String? linkedTravelBookingId;
  final String? linkedClientId;
  final String? linkedProjectId;
  final String? linkedGoalId;
  final String? initialPurchaseItemName;
  final String? initialShop;
  final String? initialNeedWantType;
  final String? initialSpendingNature;

  const AddTransactionScreen({
    super.key,
    this.transactionIdToEdit,
    this.transactionIdToDuplicate,
    this.initialMoneyAction,
    this.initialType,
    this.initialContext,
    this.initialAccountId,
    this.initialToAccountId,
    this.initialCategoryId,
    this.initialAmount,
    this.initialTitle,
    this.initialNote,
    this.initialLifeArea,
    this.linkedBillId,
    this.linkedSubscriptionId,
    this.linkedInvestmentId,
    this.linkedWishlistId,
    this.linkedPendingPaymentId,
    this.linkedTravelId,
    this.linkedTravelBookingId,
    this.linkedClientId,
    this.linkedProjectId,
    this.linkedGoalId,
    this.initialPurchaseItemName,
    this.initialShop,
    this.initialNeedWantType,
    this.initialSpendingNature,
  });

  @override
  ConsumerState<AddTransactionScreen> createState() => _AddTransactionScreenState();
}

class _AddTransactionScreenState extends ConsumerState<AddTransactionScreen> {
  final _amountController = TextEditingController();
  final _titleController = TextEditingController();
  final _noteController = TextEditingController();
  final _shopController = TextEditingController();
  final _itemNameController = TextEditingController();

  late MoneyActionConfig _selectedAction;
  
  DateTime _selectedDate = DateTime.now();
  String? _accountId;
  String? _toAccountId;
  String? _categoryId;
  String? _lifeArea;
  String? _needWantType;
  String? _spendingNature;
  String? _satisfaction;
  
  String? _linkedBillId;
  String? _linkedSubscriptionId;
  String? _linkedInvestmentId;
  String? _linkedWishlistId;
  String? _linkedPendingPaymentId;
  String? _linkedTravelId;
  String? _linkedTravelBookingId;
  String? _linkedClientId;
  String? _linkedProjectId;
  String? _linkedGoalId;

  bool _isSaving = false;
  TransactionModel? _oldTxn;
  
  Timer? _debounce;
  TransactionSuggestion? _currentSuggestion;

  @override
  void initState() {
    super.initState();
    final defaultAction = MoneyActionConfig.getActionById(widget.initialMoneyAction ?? 'normal_expense') 
        ?? allMoneyActionConfigs.firstWhere((a) => a.id == 'normal_expense');
    _selectedAction = defaultAction;
    
    if (widget.initialAmount != null) _amountController.text = widget.initialAmount.toString();
    if (widget.initialTitle != null) _titleController.text = widget.initialTitle!;
    if (widget.initialNote != null) _noteController.text = widget.initialNote!;
    if (widget.initialPurchaseItemName != null) _itemNameController.text = widget.initialPurchaseItemName!;
    if (widget.initialShop != null) _shopController.text = widget.initialShop!;
    
    _accountId = widget.initialAccountId;
    _toAccountId = widget.initialToAccountId;
    _categoryId = widget.initialCategoryId;
    _lifeArea = widget.initialLifeArea ?? (_selectedAction.requiresTravel ? 'Travel' : (_selectedAction.requiresClient ? 'Business' : null));
    _needWantType = widget.initialNeedWantType;
    _spendingNature = widget.initialSpendingNature;
    _linkedBillId = widget.linkedBillId;
    _linkedSubscriptionId = widget.linkedSubscriptionId;
    _linkedInvestmentId = widget.linkedInvestmentId;
    _linkedWishlistId = widget.linkedWishlistId;
    _linkedPendingPaymentId = widget.linkedPendingPaymentId;
    _linkedTravelId = widget.linkedTravelId;
    _linkedTravelBookingId = widget.linkedTravelBookingId;
    _linkedClientId = widget.linkedClientId;
    _linkedProjectId = widget.linkedProjectId;
    _linkedGoalId = widget.linkedGoalId;

    _titleController.addListener(_onTitleChanged);
    
    if (widget.transactionIdToEdit != null) {
      _loadTransactionToEdit();
    }

    if (_linkedProjectId != null) {
      _loadProjectContext();
    }
  }

  Future<void> _loadProjectContext() async {
    try {
      final projectRepo = ref.read(projectRepositoryProvider);
      final project = await projectRepo.getProjectById(_linkedProjectId!);
      if (project != null && mounted) {
        setState(() {
          _linkedClientId = project.clientId;
          _lifeArea = 'Business';
        });
      }
    } catch (_) {}
  }

  Future<void> _loadTransactionToEdit() async {
    try {
      final repo = ref.read(transactionRepositoryProvider);
      final tx = await repo.getTransactionById(widget.transactionIdToEdit!);
      if (tx == null) return;
      
      if (mounted) {
        setState(() {
          _oldTxn = tx;
          // Converted amounts can carry long decimals: show the currency's.
          _amountController.text = _amountForField(tx.amount);
          _titleController.text = tx.title ?? '';
          _noteController.text = tx.note ?? '';
          _selectedAction = MoneyActionConfig.getActionById(tx.moneyAction) 
              ?? allMoneyActionConfigs.firstWhere((a) => a.id == 'normal_expense');
          _selectedDate = tx.date;
          _accountId = tx.accountId;
          _toAccountId = tx.toAccountId;
          _categoryId = tx.categoryId;
          _lifeArea = tx.lifeArea;
          _needWantType = tx.needWantType;
          _spendingNature = tx.spendingNature;
          _satisfaction = tx.satisfaction;
          
          _linkedBillId = tx.linkedBillId;
          _linkedSubscriptionId = tx.linkedSubscriptionId;
          _linkedInvestmentId = tx.linkedInvestmentId;
          _linkedWishlistId = tx.linkedWishlistId;
          _linkedPendingPaymentId = tx.linkedPendingPaymentId;
          _linkedTravelId = tx.linkedTravelId;
          _linkedTravelBookingId = tx.linkedTravelBookingId;
          _linkedClientId = tx.linkedClientId;
          _linkedProjectId = tx.linkedProjectId;
        });
      }
    } catch (e) {
      // Ignored for now
    }
  }

  void _onTitleChanged() {
    if (_debounce?.isActive ?? false) _debounce!.cancel();
    _debounce = Timer(const Duration(milliseconds: 400), () async {
      final title = _titleController.text.trim();
      if (title.isEmpty) {
        if (mounted) setState(() => _currentSuggestion = null);
        return;
      }
      final svc = ref.read(smartTransactionSuggestionProvider);
      final suggestion = await svc.suggest(title);
      if (mounted) {
        setState(() => _currentSuggestion = suggestion);
      }
    });
  }

  void _applySuggestion() {
    if (_currentSuggestion == null) return;
    setState(() {
      if (_currentSuggestion!.categoryId != null) _categoryId = _currentSuggestion!.categoryId;
      if (_currentSuggestion!.lifeArea != null) _lifeArea = _currentSuggestion!.lifeArea;
      if (_currentSuggestion!.needWantType != null) _needWantType = _currentSuggestion!.needWantType;
      if (_currentSuggestion!.spendingNature != null) _spendingNature = _currentSuggestion!.spendingNature;
      if (_currentSuggestion!.accountId != null) _accountId = _currentSuggestion!.accountId;
      if (_currentSuggestion!.linkedClientId != null) _linkedClientId = _currentSuggestion!.linkedClientId;
      if (_currentSuggestion!.linkedProjectId != null) _linkedProjectId = _currentSuggestion!.linkedProjectId;
      if (_currentSuggestion!.linkedTravelId != null) _linkedTravelId = _currentSuggestion!.linkedTravelId;
      if (_currentSuggestion!.moneyAction != null) {
        _selectedAction = allMoneyActionConfigs.firstWhere((a) => a.id == _currentSuggestion!.moneyAction, orElse: () => _selectedAction);
      }
      _currentSuggestion = null;
    });
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: const Text('Suggestion applied successfully!'),
      backgroundColor: context.appColors.primary,
      behavior: SnackBarBehavior.floating,
      duration: const Duration(seconds: 2),
    ));
  }

  Future<void> _openSmartAdd() async {
    final result = await showDialog<SmartAddResult>(
      context: context,
      builder: (context) => const SmartAddDialog(),
    );

    if (!mounted) return;
    if (result != null) {
      setState(() {
        if (result.amount != null) {
          _amountController.text = result.amount.toString();
        }
        if (result.title != null) {
          _titleController.text = result.title!;
        }
        if (result.moneyAction != null) {
          _selectedAction = allMoneyActionConfigs.firstWhere(
            (a) => a.id == result.moneyAction,
            orElse: () => _selectedAction,
          );
        }
      });
      AppFeedback.info(context, title: 'Info', message: 'Smart Add applied successfully!');
    }
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _titleController.removeListener(_onTitleChanged);
    _amountController.dispose();
    _titleController.dispose();
    _noteController.dispose();
    _shopController.dispose();
    _itemNameController.dispose();
    super.dispose();
  }

  /// [value] as typed in the amount field: no trailing zeros, at most the
  /// currency's decimals.
  static String _amountForField(double value) {
    final digits = CurrencyFormatter.decimalDigits;
    final rounded = value.toStringAsFixed(digits < 2 ? 2 : digits);
    return rounded.contains('.') ? rounded.replaceFirst(RegExp(r'\.?0+$'), '') : rounded;
  }

  /// Whether the action's (from) account picker lists trading accounts.
  static bool _pickerFromIsTrading(MoneyActionConfig action) =>
      action.requiresTradingAccount && action.id != 'trading_deposit';

  /// Whether the action's destination picker lists trading accounts.
  static bool _pickerToIsTrading(MoneyActionConfig action) => action.id == 'trading_deposit';

  Future<void> _saveTransaction() async {
    final amount = double.tryParse(_amountController.text) ?? 0.0;
    
    // Validation
    if (amount <= 0) {
      _showError('Amount must be greater than 0');
      return;
    }
    if (_accountId == null) {
      _showError('Please select an account');
      return;
    }
    if (_selectedAction.requiresToAccount && _toAccountId == null) {
      _showError('Please select a destination account');
      return;
    }
    if (_selectedAction.id == 'trading_deposit' && _toAccountId == null) {
      _showError('Please select a trading account');
      return;
    }
    if (_selectedAction.id == 'trading_withdrawal' && _toAccountId == null) {
      _showError('Please select a destination account');
      return;
    }
    if (_accountId == _toAccountId) {
      _showError('Source and destination accounts cannot be the same');
      return;
    }
    if (_selectedAction.requiresCategory && _categoryId == null) {
      _showError('Please select a category');
      return;
    }
    if (_selectedAction.requiresInvestment && _linkedInvestmentId == null) {
      _showError('Please select an investment');
      return;
    }
    if (_selectedAction.requiresBill && _linkedBillId == null) {
      _showError('Please select a bill');
      return;
    }
    if (_selectedAction.requiresSubscription && _linkedSubscriptionId == null) {
      _showError('Please select a subscription');
      return;
    }
    if (_selectedAction.requiresTravel && _linkedTravelId == null) {
      _showError('Please select a travel trip');
      return;
    }
    if (_selectedAction.requiresClient && _linkedClientId == null) {
      _showError('Please select a client');
      return;
    }
    if (_selectedAction.id == 'client_payment' && _linkedProjectId == null) {
      _showError('Select a project to record this payment.');
      return;
    }
    if (_selectedAction.requiresProject && _linkedProjectId == null) {
      _showError('Please select a project');
      return;
    }
    if (_selectedAction.requiresGoal && _linkedGoalId == null) {
      _showError('Please select a goal');
      return;
    }
    if (_selectedAction.requiresPendingPayment && _linkedPendingPaymentId == null) {
      _showError('Please select a pending payment to settle');
      return;
    }

    setState(() => _isSaving = true);

    try {
      final txnRepo = ref.read(transactionRepositoryProvider);
      // Editing without touching the amount keeps the exact stored amount
      // and what it was first entered as (before a currency change).
      final old = _oldTxn;
      final amountUnchanged = old != null && _amountForField(old.amount) == _amountController.text.trim();
      final newTxn = TransactionModel(
        id: widget.transactionIdToEdit ?? const Uuid().v4(),
        type: _selectedAction.type,
        moneyAction: _selectedAction.id,
        amount: amountUnchanged ? old.amount : amount,
        originalCurrency: amountUnchanged ? old.originalCurrency : null,
        originalAmount: amountUnchanged ? old.originalAmount : null,
        exchangeRate: amountUnchanged ? old.exchangeRate : null,
        accountId: _accountId!,
        toAccountId: (_selectedAction.requiresToAccount || _selectedAction.id == 'trading_deposit' || _selectedAction.id == 'trading_withdrawal') ? _toAccountId : null,
        categoryId: _categoryId,
        title: _titleController.text.isNotEmpty ? _titleController.text : _selectedAction.title,
        note: _noteController.text.isNotEmpty ? _noteController.text : null,
        date: _selectedDate,
        lifeArea: _lifeArea,
        needWantType: _needWantType,
        spendingNature: _spendingNature,
        purchaseItemName: _itemNameController.text.isNotEmpty ? _itemNameController.text : null,
        shop: _shopController.text.isNotEmpty ? _shopController.text : null,
        satisfaction: _satisfaction,
        linkedBillId: _linkedBillId,
        linkedSubscriptionId: _linkedSubscriptionId,
        linkedInvestmentId: _linkedInvestmentId,
        linkedWishlistId: _linkedWishlistId,
        linkedPendingPaymentId: _linkedPendingPaymentId,
        linkedTravelId: _linkedTravelId,
        linkedTravelBookingId: _linkedTravelBookingId,
        linkedClientId: _linkedClientId,
        linkedProjectId: _linkedProjectId,
        peopleMoneyNature: _oldTxn?.peopleMoneyNature,
        repaymentStatus: _oldTxn?.repaymentStatus,
        receivedFromName: _oldTxn?.receivedFromName,
        receivedFromType: _oldTxn?.receivedFromType,
        paidToName: _oldTxn?.paidToName,
        paidToType: _oldTxn?.paidToType,
        createdAt: _oldTxn?.createdAt ?? DateTime.now(),
        updatedAt: DateTime.now(),
      );

      // Save via atomic workflows
      if (_selectedAction.requiresBill && _linkedBillId != null) {
        await txnRepo.payBill(_linkedBillId!, newTxn);
      } else if (_selectedAction.requiresSubscription && _linkedSubscriptionId != null) {
        await txnRepo.renewSubscription(_linkedSubscriptionId!, newTxn);
      } else if (_selectedAction.id == 'purchase' && _linkedWishlistId != null) {
        await txnRepo.buyWishlistItem(_linkedWishlistId!, newTxn);
      } else if (_linkedPendingPaymentId != null) {
        await txnRepo.settlePendingPayment(_linkedPendingPaymentId!, newTxn);
      } else if (_selectedAction.id == 'travel_booking' && _linkedTravelBookingId != null) {
        await txnRepo.payTravelBooking(_linkedTravelBookingId!, newTxn);
      } else if (_selectedAction.requiresGoal && _linkedGoalId != null) {
        await txnRepo.recordGoalMovement(_linkedGoalId!, newTxn, _selectedAction.id == 'goal_contribution');
      } else {
        if (widget.transactionIdToEdit != null) {
          final oldTxn = await txnRepo.getTransactionById(widget.transactionIdToEdit!);
          if (oldTxn != null) {
            await txnRepo.updateTransactionWithBalanceUpdate(oldTxn, newTxn);
          } else {
            await txnRepo.insertTransactionWithBalanceUpdate(newTxn);
          }
        } else {
          await txnRepo.insertTransactionWithBalanceUpdate(newTxn);
        }
      }

      _invalidateProviders();

      if (mounted) {
        context.pop();
      }
    } catch (e) {
      _showError('Error saving transaction: $e');
      setState(() => _isSaving = false);
    }
  }

  void _invalidateProviders() {
    ref.invalidate(accountsProvider);
    ref.invalidate(totalBalanceProvider);
    ref.invalidate(availableBalanceProvider);
    ref.invalidate(currentMonthSummaryProvider);
    ref.invalidate(recentTransactionsProvider);
    ref.invalidate(todaysSpendingProvider);
    ref.invalidate(transactionsProvider);
    ref.invalidate(billsProvider);
    ref.invalidate(subscriptionsProvider);
    ref.invalidate(pendingPaymentsProvider);
    ref.invalidate(wishlistProvider);
    ref.invalidate(goalsProvider);
    ref.invalidate(investmentsProvider);
    ref.invalidate(spendingCalendarProvider);
    ref.invalidate(forecastProvider);
    ref.invalidate(analyticsProvider);
    ref.invalidate(businessAnalyticsProvider);
    ref.invalidate(clientsProvider);
    ref.invalidate(projectsProvider);
    ref.invalidate(cashAuditsProvider);
    ref.invalidate(peopleLedgerProvider);
    ref.invalidate(peopleMoneySummaryProvider);
    ref.invalidate(tradingAccountsProvider);
    ref.invalidate(tradingMetricsProvider);
    ref.invalidate(filteredTradingTransactionsProvider);
    ref.invalidate(globalSearchProvider);
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(message),
      backgroundColor: context.appColors.expense,
      behavior: SnackBarBehavior.floating,
    ));
  }

  Color _getActionColor() {
    if (_selectedAction.type == 'income') return context.appColors.income;
    if (_selectedAction.type == 'expense') return context.appColors.expense;
    return context.appColors.primary;
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final actionColor = _getActionColor();

    return Scaffold(
      backgroundColor: colors.background,
      appBar: AppBar(
        title: Text(widget.transactionIdToEdit != null ? 'Edit Transaction' : 'Add Transaction', style: const TextStyle(fontWeight: FontWeight.w600)),
        actions: [
          IconButton(
            onPressed: () async {
              final result = await showDialog<bool>(
                context: context,
                builder: (ctx) => const VoiceTransactionDialog(),
              );
              if (result == true) {
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Transaction saved via Voice Add')),
                  );
                  context.pop();
                }
              }
            },
            icon: Icon(FluentIcons.mic_24_regular, color: colors.primary),
            tooltip: 'Voice Add',
          ),
          TextButton.icon(
            onPressed: _openSmartAdd,
            icon: Icon(Icons.auto_awesome, color: colors.primary, size: 18),
            label: Text('Smart Add', style: TextStyle(color: colors.primary)),
          ),
        ],
        centerTitle: true,
        backgroundColor: colors.background,
        elevation: 0,
        scrolledUnderElevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Action Picker
            InkWell(
              onTap: () async {
                final selected = await showModalBottomSheet<MoneyActionConfig>(
                  context: context,
                  isScrollControlled: true,
                  backgroundColor: Colors.transparent,
                  builder: (context) => MoneyActionBottomSheet(initialSelectionId: _selectedAction.id),
                );
                if (selected != null && selected.id != _selectedAction.id) {
                  final accounts = await ref.read(accountsProvider.future);
                  bool isTrading(String? id) =>
                      accounts.any((a) => a.id == id && a.type.toLowerCase() == 'trading');
                  if (selected.requiresTradingAccount) {
                    final hasTrading = accounts.any((a) => a.type.toLowerCase() == 'trading');
                    if (!hasTrading) {
                      if (!context.mounted) return;
                      showDialog(
                        context: context,
                        builder: (context) => AlertDialog(
                          title: const Text('No Trading Account found'),
                          content: const Text('Create a Trading Account first to record trading deposits, withdrawals, profit, loss, or charges.'),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(context),
                              child: const Text('Cancel'),
                            ),
                            FilledButton(
                              onPressed: () {
                                Navigator.pop(context);
                                context.push('/accounts/add?type=trading');
                              },
                              child: const Text('Create Trading Account'),
                            ),
                          ],
                        ),
                      );
                      return; // Do not switch to trading action
                    }
                  }
                  if (!mounted) return;
                  setState(() {
                    _selectedAction = selected;
                    _categoryId = null;
                    // Drop an account the new action's picker would not offer
                    // (a bank account for Trading Profit, say).
                    if (_accountId != null && isTrading(_accountId) != _pickerFromIsTrading(selected)) {
                      _accountId = null;
                    }
                    if (_toAccountId != null && isTrading(_toAccountId) != _pickerToIsTrading(selected)) {
                      _toAccountId = null;
                    }
                    if (_selectedAction.requiresTravel) _lifeArea = 'Travel';
                    if (_selectedAction.requiresClient) _lifeArea = 'Business';
                  });
                }
              },
              borderRadius: BorderRadius.circular(16),
              child: InputDecorator(
                decoration: InputDecoration(
                  labelText: 'What are you adding?',
                  prefixIcon: Icon(_selectedAction.icon, color: colors.textSecondary),
                  suffixIcon: Icon(FluentIcons.chevron_down_24_regular, color: colors.textSecondary),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide(color: colors.border)),
                  enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide(color: colors.border)),
                ),
                child: Text(
                  _selectedAction.title,
                  style: TextStyle(color: colors.textPrimary, fontSize: 16, fontWeight: FontWeight.w500),
                ),
              ),
            ),
            const SizedBox(height: 32),
            
            // Amount Input
            AmountInput(
              controller: _amountController,
              color: actionColor.withValues(alpha: 0.8), // A bit softer to match screenshot style
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            
            // Quick Amounts
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [50, 100, 200, 500].map((val) => Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: OutlinedButton(
                    onPressed: () {
                      final current = double.tryParse(_amountController.text) ?? 0.0;
                      final total = current + val;
                      // Keep cents typed before (12.50 + 100 = 112.50).
                      _amountController.text = total == total.roundToDouble()
                          ? total.toStringAsFixed(0)
                          : total.toStringAsFixed(2);
                    },
                    style: OutlinedButton.styleFrom(
                      foregroundColor: actionColor,
                      side: BorderSide(color: actionColor.withValues(alpha: 0.5)),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    ),
                    child: Text('+${CurrencyFormatter.symbol}$val'),
                  ),
                )).toList(),
              ),
            ),
            const SizedBox(height: 32),

            // Dynamic Form Fields
            if (_selectedAction.requiresCategory) ...[
              CategoryPickerField(
                type: _selectedAction.type == 'income' ? 'income' : 'expense',
                selectedCategoryId: _categoryId,
                onChanged: (val) => setState(() => _categoryId = val),
              ),
              const SizedBox(height: 16),
            ],
            
            if (_selectedAction.id == 'trading_deposit') ...[
              AccountPickerField(
                label: 'From Account',
                selectedAccountId: _accountId,
                onChanged: (val) => setState(() => _accountId = val),
                excludeType: 'trading',
              ),
              const SizedBox(height: 16),
              AccountPickerField(
                label: 'Trading Account',
                selectedAccountId: _toAccountId,
                onChanged: (val) => setState(() => _toAccountId = val),
                filterByType: 'trading',
              ),
              const SizedBox(height: 16),
            ] else if (_selectedAction.id == 'trading_withdrawal') ...[
              AccountPickerField(
                label: 'Trading Account',
                selectedAccountId: _accountId,
                onChanged: (val) => setState(() => _accountId = val),
                filterByType: 'trading',
              ),
              const SizedBox(height: 16),
              AccountPickerField(
                label: 'To Account',
                selectedAccountId: _toAccountId,
                onChanged: (val) => setState(() => _toAccountId = val),
                excludeType: 'trading',
              ),
              const SizedBox(height: 16),
            ] else if (_selectedAction.requiresTradingAccount) ...[
              // Trading profit, loss and charges change the trading account.
              AccountPickerField(
                label: 'Trading Account',
                selectedAccountId: _accountId,
                onChanged: (val) => setState(() => _accountId = val),
                filterByType: 'trading',
              ),
              const SizedBox(height: 16),
            ] else ...[
              AccountPickerField(
                label: _selectedAction.requiresToAccount ? 'From Account' : 'Account',
                selectedAccountId: _accountId,
                onChanged: (val) => setState(() => _accountId = val),
                excludeType: 'trading',
              ),
              const SizedBox(height: 16),
              
              if (_selectedAction.requiresToAccount) ...[
                AccountPickerField(
                  label: 'To Account',
                  selectedAccountId: _toAccountId,
                  onChanged: (val) => setState(() => _toAccountId = val),
                  excludeType: 'trading',
                ),
                const SizedBox(height: 16),
              ],
            ],

            if (_selectedAction.requiresCategory || _selectedAction.id == 'purchase') ...[
              LifeAreaPickerField(
                selectedLifeAreaId: _lifeArea,
                onChanged: (val) => setState(() => _lifeArea = val),
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                key: ValueKey('_needWantType-$_needWantType'), // re-key: initialValue is read once
                initialValue: _needWantType,
                decoration: InputDecoration(labelText: 'Need / Want', prefixIcon: Icon(FluentIcons.heart_24_regular, color: colors.textSecondary), border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)), enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide(color: colors.border))),
                items: ['Need', 'Want', 'Waste', 'Growth'].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
                onChanged: (val) => setState(() => _needWantType = val),
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                key: ValueKey('_spendingNature-$_spendingNature'), // re-key: initialValue is read once
                initialValue: _spendingNature,
                decoration: InputDecoration(labelText: 'Spending Nature', prefixIcon: Icon(FluentIcons.money_24_regular, color: colors.textSecondary), border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)), enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide(color: colors.border))),
                items: ['Fixed', 'Variable'].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
                onChanged: (val) => setState(() => _spendingNature = val),
              ),
              const SizedBox(height: 16),
            ],
            
            if (_selectedAction.id == 'purchase') ...[
              TextFormField(
                controller: _itemNameController,
                decoration: InputDecoration(labelText: 'Item Name', prefixIcon: Icon(FluentIcons.tag_24_regular, color: colors.textSecondary), border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)), enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide(color: colors.border))),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _shopController,
                decoration: InputDecoration(labelText: 'Shop / Merchant', prefixIcon: Icon(FluentIcons.building_shop_24_regular, color: colors.textSecondary), border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)), enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide(color: colors.border))),
              ),
              const SizedBox(height: 16),
            ],

            // Linked Context Form Fields
            if (_selectedAction.requiresInvestment) ...[
              InvestmentPickerField(selectedInvestmentId: _linkedInvestmentId, onChanged: (val) => setState(() => _linkedInvestmentId = val)),
              const SizedBox(height: 16),
            ],
            if (_selectedAction.requiresTravel) ...[
              TravelPickerField(selectedTravelId: _linkedTravelId, onChanged: (val) => setState(() => _linkedTravelId = val)),
              const SizedBox(height: 16),
            ],
            if (_selectedAction.requiresClient) ...[
              ClientPickerField(selectedClientId: _linkedClientId, onChanged: (val) => setState(() => _linkedClientId = val)),
              const SizedBox(height: 16),
            ],
            if (_selectedAction.requiresProject) ...[
              ProjectPickerField(clientId: _linkedClientId, selectedProjectId: _linkedProjectId, onChanged: (val) => setState(() => _linkedProjectId = val)),
              const SizedBox(height: 16),
            ],
            if (_selectedAction.requiresBill) ...[
              BillPickerField(selectedBillId: _linkedBillId, onChanged: (val) => setState(() => _linkedBillId = val)),
              const SizedBox(height: 16),
            ],
            if (_selectedAction.requiresSubscription) ...[
              SubscriptionPickerField(selectedSubscriptionId: _linkedSubscriptionId, onChanged: (val) => setState(() => _linkedSubscriptionId = val)),
              const SizedBox(height: 16),
            ],
            if (_selectedAction.requiresGoal) ...[
              GoalPickerField(selectedGoalId: _linkedGoalId, onChanged: (val) => setState(() => _linkedGoalId = val)),
              const SizedBox(height: 16),
            ],
            if (_selectedAction.requiresPendingPayment) ...[
              PendingPaymentPickerField(selectedPendingPaymentId: _linkedPendingPaymentId, onChanged: (val) => setState(() => _linkedPendingPaymentId = val)),
              const SizedBox(height: 16),
            ],

            InkWell(
              onTap: () async {
                final date = await showDatePicker(
                  context: context,
                  initialDate: _selectedDate,
                  firstDate: DateTime(2000),
                  lastDate: DateTime(2100),
                );
                if (date != null) setState(() => _selectedDate = date);
              },
              borderRadius: BorderRadius.circular(16),
              child: InputDecorator(
                decoration: InputDecoration(
                  labelText: 'Date',
                  prefixIcon: Icon(FluentIcons.calendar_24_regular, color: colors.textSecondary),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide(color: colors.border)),
                  enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide(color: colors.border)),
                ),
                child: Text('${_selectedDate.day}/${_selectedDate.month}/${_selectedDate.year}'),
              ),
            ),
            const SizedBox(height: 16),
            
            TextFormField(
              controller: _titleController,
              decoration: InputDecoration(
                labelText: 'Title',
                prefixIcon: Icon(FluentIcons.text_font_24_regular, color: colors.textSecondary),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
                enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide(color: colors.border)),
              ),
            ),
            if (_currentSuggestion != null) ...[
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: context.appColors.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: context.appColors.primary.withValues(alpha: 0.3)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.auto_awesome, color: context.appColors.primary, size: 20),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'MoneyPilot suggests: ${_currentSuggestion!.reason}',
                            style: TextStyle(color: context.appColors.textPrimary, fontWeight: FontWeight.bold),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Suggested: '
                      '${_currentSuggestion!.categoryName != null ? '${_currentSuggestion!.categoryName}, ' : ''}'
                      '${_currentSuggestion!.lifeArea != null ? '${_currentSuggestion!.lifeArea}, ' : ''}'
                      '${_currentSuggestion!.needWantType != null ? '${_currentSuggestion!.needWantType}, ' : ''}'
                      '${_currentSuggestion!.moneyAction != null ? 'Action, ' : ''}'
                      '${_currentSuggestion!.accountId != null ? 'Account, ' : ''}'
                      '${_currentSuggestion!.receivedFromName != null ? 'From ${_currentSuggestion!.receivedFromName}, ' : ''}'
                      '${_currentSuggestion!.paidToName != null ? 'To ${_currentSuggestion!.paidToName}, ' : ''}'
                      .replaceAll(RegExp(r', $'), ''),
                      style: TextStyle(color: context.appColors.textSecondary, fontSize: 13),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        TextButton(
                          onPressed: () => setState(() => _currentSuggestion = null),
                          child: Text('Ignore', style: TextStyle(color: context.appColors.textSecondary)),
                        ),
                        const SizedBox(width: 8),
                        ElevatedButton(
                          onPressed: _applySuggestion,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: context.appColors.primary,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                            minimumSize: Size.zero,
                          ),
                          child: const Text('Apply', style: TextStyle(color: Colors.white)),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 16),
            
            TextFormField(
              controller: _noteController,
              decoration: InputDecoration(
                labelText: 'Note (Optional)',
                prefixIcon: Icon(FluentIcons.text_description_24_regular, color: colors.textSecondary),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
                enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide(color: colors.border)),
              ),
              maxLines: 2,
              minLines: 1,
            ),
            
            const SizedBox(height: 32),
            SizedBox(
              height: 56,
              child: ElevatedButton(
                onPressed: _isSaving ? null : _saveTransaction,
                style: ElevatedButton.styleFrom(
                  backgroundColor: actionColor,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  elevation: 0,
                ),
                child: _isSaving
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text('Save Transaction', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
              ),
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }
}
