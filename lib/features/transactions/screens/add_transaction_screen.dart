import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:fluentui_system_icons/fluentui_system_icons.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';

import '../services/smart_transaction_suggestion_service.dart';
import '../models/transaction_suggestion_model.dart';
import '../../../core/theme/app_colors_extension.dart';
import '../../../core/widgets/amount_input.dart';
import '../../../core/widgets/app_ui.dart';
import '../../../core/widgets/money_text.dart';
import '../../../core/widgets/quick_amount_buttons.dart';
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
import '../../../core/currency/exchange_rate_service.dart';
import '../../currency/widgets/currency_list.dart';
import '../utils/transaction_mapper.dart';
import '../../../data/models/life_area_model.dart';
import '../../life_areas/providers/life_areas_provider.dart';
import '../../life_areas/utils/life_area_lookup.dart';
import '../../../core/utils/spending_nature.dart';
import '../../../core/utils/need_want_type.dart';
import '../../../core/utils/text_utils.dart';
import '../../../core/widgets/app_dropdown_field.dart';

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

  /// The currency the amount is typed in; null means the app's currency.
  String? _entryCurrency;

  /// 1 [_entryCurrency] in the app's currency, and where that rate came from.
  double? _rate;
  String? _rateNote;
  bool _rateLoading = false;
  
  Timer? _debounce;
  TransactionSuggestion? _currentSuggestion;

  @override
  void initState() {
    super.initState();
    final defaultAction = MoneyActionConfig.getActionById(widget.initialMoneyAction ?? 'normal_expense') 
        ?? allMoneyActionConfigs.firstWhere((a) => a.id == 'normal_expense');
    _selectedAction = defaultAction;
    
    if (widget.initialAmount != null) _amountController.text = _amountForField(widget.initialAmount!);
    if (widget.initialTitle != null) _titleController.text = widget.initialTitle!;
    if (widget.initialNote != null) _noteController.text = widget.initialNote!;
    if (widget.initialPurchaseItemName != null) _itemNameController.text = widget.initialPurchaseItemName!;
    if (widget.initialShop != null) _shopController.text = widget.initialShop!;
    
    _accountId = widget.initialAccountId;
    _toAccountId = widget.initialToAccountId;
    _categoryId = widget.initialCategoryId;
    _lifeArea = widget.initialLifeArea ?? (_selectedAction.requiresTravel ? 'Travel' : (_selectedAction.requiresClient ? 'Business' : null));
    _needWantType = normalizeNeedWant(widget.initialNeedWantType);
    _spendingNature = normalizeSpendingNature(widget.initialSpendingNature);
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
          final foreign = foreignCurrencyOf(tx);
          if (foreign != null) {
            // Entered in another currency: it is edited in that currency,
            // at the rate it was saved with unless the currency changes.
            _entryCurrency = foreign;
            _rate = tx.exchangeRate ?? (tx.originalAmount! != 0 ? tx.amount / tx.originalAmount! : null);
            _rateNote = 'Rate used when saved';
            _amountController.text = _amountForField(tx.originalAmount!, foreign);
          } else {
            // Converted amounts can carry long decimals: show the currency's.
            _amountController.text = _amountForField(tx.amount);
          }
          _titleController.text = tx.title ?? '';
          _noteController.text = tx.note ?? '';
          _selectedAction = MoneyActionConfig.getActionById(tx.moneyAction) 
              ?? allMoneyActionConfigs.firstWhere((a) => a.id == 'normal_expense');
          _selectedDate = tx.date;
          _accountId = tx.accountId;
          _toAccountId = tx.toAccountId;
          _categoryId = tx.categoryId;
          _lifeArea = tx.lifeArea;
          _needWantType = normalizeNeedWant(tx.needWantType);
          _spendingNature = normalizeSpendingNature(tx.spendingNature);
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
          _linkedGoalId = tx.linkedGoalId;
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
      if (_currentSuggestion!.needWantType != null) _needWantType = normalizeNeedWant(_currentSuggestion!.needWantType);
      if (_currentSuggestion!.spendingNature != null) _spendingNature = normalizeSpendingNature(_currentSuggestion!.spendingNature);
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
          _amountController.text = _amountForField(result.amount!);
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
  static String _amountForField(double value, [String? code]) {
    final digits = code == null ? CurrencyFormatter.decimalDigits : CurrencyFormatter.decimalDigitsOf(code);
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
    // A destination left over from an earlier action (Transfer, say) is
    // not used by this one, so only compare when the action has one.
    final usesToAccount = _selectedAction.requiresToAccount || _selectedAction.id == 'trading_deposit' || _selectedAction.id == 'trading_withdrawal';
    if (usesToAccount && _accountId == _toAccountId) {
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
    // Goal moves saved before goal links were stored have no link, and the
    // goal already counted them: editing one must not count it again.
    final legacyGoalEdit = _oldTxn != null && _oldTxn!.linkedGoalId == null &&
        (_oldTxn!.moneyAction == 'goal_contribution' || _oldTxn!.moneyAction == 'goal_withdrawal');
    if (_selectedAction.requiresGoal && _linkedGoalId == null && !legacyGoalEdit) {
      _showError('Please select a goal');
      return;
    }
    if (_selectedAction.requiresPendingPayment && _linkedPendingPaymentId == null) {
      _showError('Please select a pending payment to settle');
      return;
    }
    if (_entryCurrency != null && (_rate == null || _rate! <= 0)) {
      _showError('Enter the exchange rate for $_entryCurrency first');
      return;
    }

    setState(() => _isSaving = true);

    try {
      final txnRepo = ref.read(transactionRepositoryProvider);
      // The amount is typed in [entry]; totals use it converted to the
      // app's currency. Editing without touching the amount or currency
      // keeps exactly what is stored.
      final main = CurrencyFormatter.currencyCode;
      final entry = _entryCurrency ?? main;
      final rate = _entryCurrency == null ? 1.0 : _rate!;
      final old = _oldTxn;
      final oldForeign = old == null ? null : foreignCurrencyOf(old);
      final amountUnchanged = old != null &&
          (oldForeign ?? main) == entry &&
          (oldForeign == null ? _amountForField(old.amount) : _amountForField(old.originalAmount!, oldForeign)) ==
              _amountController.text.trim();
      // Auto-filled life areas are names ("Business"); save the area's id,
      // as the picker does.
      final lifeAreas = _lifeArea == null
          ? const <LifeAreaModel>[]
          : await ref.read(lifeAreasProvider.future).catchError((_) => <LifeAreaModel>[]);
      final newTxn = TransactionModel(
        id: widget.transactionIdToEdit ?? const Uuid().v4(),
        type: _selectedAction.type,
        moneyAction: _selectedAction.id,
        amount: amountUnchanged ? old.amount : amount * rate,
        originalCurrency: amountUnchanged ? old.originalCurrency : entry,
        originalAmount: amountUnchanged ? old.originalAmount : amount,
        exchangeRate: amountUnchanged ? old.exchangeRate : rate,
        accountId: _accountId!,
        toAccountId: usesToAccount ? _toAccountId : null,
        categoryId: _categoryId,
        title: tidyText(_titleController.text) ?? _selectedAction.title,
        note: tidyText(_noteController.text),
        date: _selectedDate,
        lifeArea: lifeAreaIdFor(lifeAreas, _lifeArea),
        needWantType: _needWantType,
        spendingNature: _spendingNature,
        purchaseItemName: _itemNameController.text.trim().isNotEmpty ? _itemNameController.text.trim() : null,
        shop: _shopController.text.trim().isNotEmpty ? _shopController.text.trim() : null,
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
        linkedGoalId: legacyGoalEdit ? null : _linkedGoalId,
        peopleMoneyNature: _oldTxn?.peopleMoneyNature,
        repaymentStatus: _oldTxn?.repaymentStatus,
        receivedFromName: _oldTxn?.receivedFromName,
        receivedFromType: _oldTxn?.receivedFromType,
        paidToName: _oldTxn?.paidToName,
        paidToType: _oldTxn?.paidToType,
        createdAt: _oldTxn?.createdAt ?? DateTime.now(),
        updatedAt: DateTime.now(),
      );

      final existing = widget.transactionIdToEdit != null
          ? await txnRepo.getTransactionById(widget.transactionIdToEdit!)
          : null;

      if (existing != null) {
        // Editing: the bill, subscription, goal and so on were settled when
        // this was first saved. Re-running those would insert it twice and
        // pay or renew again, so only update the record and the balances.
        await txnRepo.updateTransactionWithBalanceUpdate(existing, newTxn);
      } else if (_selectedAction.requiresBill && _linkedBillId != null) {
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
        await txnRepo.insertTransactionWithBalanceUpdate(newTxn);
      }

      _invalidateProviders();

      if (mounted) {
        context.pop();
      }
    } catch (e) {
      if (!mounted) return;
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

  /// Switches to [selected], checking a trading account exists first and
  /// clearing choices the new action does not use.
  Future<void> _changeAction(MoneyActionConfig selected) async {
    if (selected.id == _selectedAction.id) return;
    final accounts = await ref.read(accountsProvider.future);
    bool isTrading(String? id) => accounts.any((a) => a.id == id && a.type.toLowerCase() == 'trading');
    if (selected.requiresTradingAccount) {
      final hasTrading = accounts.any((a) => a.type.toLowerCase() == 'trading');
      if (!hasTrading) {
        if (!mounted) return;
        showDialog(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('No trading account yet'),
            content: const Text('Create a trading account first to record trading deposits, withdrawals, profit, loss or charges.'),
            actions: [
              TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
              FilledButton(
                onPressed: () {
                  Navigator.pop(context);
                  context.push('/accounts/add?type=trading');
                },
                child: const Text('Create trading account'),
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

  Future<void> _pickAction() async {
    final selected = await showModalBottomSheet<MoneyActionConfig>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => MoneyActionBottomSheet(initialSelectionId: _selectedAction.id),
    );
    if (selected != null) await _changeAction(selected);
  }

  Future<void> _openVoiceAdd() async {
    final result = await showDialog<bool>(
      context: context,
      builder: (ctx) => const VoiceTransactionDialog(),
    );
    if (result == true && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Transaction saved via Voice Add')),
      );
      context.pop();
    }
  }

  Future<void> _pickEntryCurrency() async {
    final main = CurrencyFormatter.currencyCode;
    final current = _entryCurrency ?? main;
    final code = await showCurrencyPickerSheet(context, selectedCode: current, title: 'Currency of this transaction');
    if (code == null || !mounted || code.toUpperCase() == current) return;
    final picked = code.toUpperCase();
    setState(() {
      _entryCurrency = picked == main ? null : picked;
      _rate = null;
      _rateNote = null;
    });
    await _loadRate();
  }

  /// Today's rate for [_entryCurrency]: live when online, else the last
  /// saved one; none at all leaves the user to type it in.
  Future<void> _loadRate() async {
    final code = _entryCurrency;
    if (code == null) return;
    setState(() => _rateLoading = true);
    RateQuote? quote;
    try {
      quote = await ref.read(exchangeRateServiceProvider).quote(code, CurrencyFormatter.currencyCode);
    } catch (_) {}
    if (!mounted || _entryCurrency != code) return;
    setState(() {
      _rateLoading = false;
      _rate = quote?.rate;
      _rateNote = quote == null
          ? null
          : quote.source == 'manual'
              ? 'Your rate'
              : quote.isLive
                  ? 'Live rate'
                  : 'Saved rate from ${DateFormat('d MMM').format(quote.asOf)}';
    });
  }

  Future<void> _editRate() async {
    final code = _entryCurrency;
    if (code == null) return;
    final main = CurrencyFormatter.currencyCode;
    final typed = await showDialog<double>(
      context: context,
      builder: (_) => _RateDialog(from: code, to: main, initial: _rate),
    );
    if (typed == null || !mounted) return;
    setState(() {
      _rate = typed;
      _rateNote = 'Your rate';
    });
    try {
      await ref.read(exchangeRateServiceProvider).saveManualRate(code, main, typed);
    } catch (_) {
      // Still used for this transaction; just not kept for offline use.
    }
  }

  /// "1 USD = 83.42 INR · ≈ ₹1,043" under the amount, with a way to change
  /// the rate.
  Widget _rateLine(BuildContext context) {
    final colors = context.appColors;
    final code = _entryCurrency!;
    final main = CurrencyFormatter.currencyCode;
    final style = TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: colors.textSecondary);
    if (_rateLoading) {
      return Text('Getting the $code rate…', textAlign: TextAlign.center, style: style);
    }
    if (_rate == null) {
      return Center(
        child: TextButton.icon(
          onPressed: _editRate,
          icon: const Icon(FluentIcons.edit_16_regular, size: 16),
          label: Text('No $code rate yet · Enter rate'),
        ),
      );
    }
    return ListenableBuilder(
      listenable: _amountController,
      builder: (context, _) {
        final typed = double.tryParse(_amountController.text) ?? 0;
        return Column(
          children: [
            Text(
              '1 $code = ${formatRate(_rate!)} $main${typed > 0 ? '  ·  ≈ ${CurrencyFormatter.format(typed * _rate!)}' : ''}',
              textAlign: TextAlign.center,
              style: style,
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (_rateNote != null) Text(_rateNote!, style: style.copyWith(color: colors.textDisabled, fontSize: 12)),
                TextButton(
                  onPressed: _editRate,
                  style: TextButton.styleFrom(visualDensity: VisualDensity.compact),
                  child: const Text('Change rate'),
                ),
              ],
            ),
          ],
        );
      },
    );
  }

  void _addQuickAmount(double value) {
    final current = double.tryParse(_amountController.text) ?? 0.0;
    final total = current + value;
    // Keep cents typed before (12.50 + 100 = 112.50).
    _amountController.text = total == total.roundToDouble() ? total.toStringAsFixed(0) : total.toStringAsFixed(2);
  }

  Future<void> _pickDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (date != null) {
      // Keep the time of day so the day's transactions stay in order.
      setState(() => _selectedDate = DateTime(date.year, date.month, date.day, _selectedDate.hour, _selectedDate.minute));
    }
  }

  bool _sameDay(DateTime a, DateTime b) => a.year == b.year && a.month == b.month && a.day == b.day;

  Widget _dayChip(String label, DateTime day) {
    final colors = context.appColors;
    final selected = _sameDay(_selectedDate, day);
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      showCheckmark: false,
      onSelected: (_) => setState(() => _selectedDate = DateTime(day.year, day.month, day.day, _selectedDate.hour, _selectedDate.minute)),
      selectedColor: colors.primary,
      labelStyle: TextStyle(color: selected ? Colors.white : colors.textPrimary, fontWeight: FontWeight.w700),
      side: BorderSide(color: selected ? colors.primary : colors.border),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final actionColor = _getActionColor();
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));
    final otherDay = !_sameDay(_selectedDate, today) && !_sameDay(_selectedDate, yesterday);
    final kindLabel = switch (_selectedAction.type) { 'income' => 'income', 'transfer' => 'transfer', _ => 'expense' };
    const gap = SizedBox(height: 10);

    return Scaffold(
      backgroundColor: colors.background,
      appBar: AppBar(
        title: Text(widget.transactionIdToEdit != null ? 'Edit transaction' : 'New transaction'),
        actions: [
          IconButton(
            onPressed: _openVoiceAdd,
            icon: Icon(FluentIcons.mic_24_regular, color: colors.primaryDark),
            tooltip: 'Voice add',
          ),
          IconButton(
            onPressed: _openSmartAdd,
            icon: Icon(FluentIcons.sparkle_24_regular, color: colors.primaryDark),
            tooltip: 'Smart add',
          ),
          const SizedBox(width: 4),
        ],
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(color: colors.surface, border: Border(top: BorderSide(color: colors.border))),
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
        child: SafeArea(
          top: false,
          child: SizedBox(
            height: 54,
            child: FilledButton(
              onPressed: _isSaving ? null : _saveTransaction,
              style: FilledButton.styleFrom(
                backgroundColor: actionColor,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              ),
              child: _isSaving
                  ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.4))
                  : ListenableBuilder(
                      listenable: _amountController,
                      builder: (context, _) {
                        final amount = double.tryParse(_amountController.text) ?? 0;
                        const style = TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: Colors.white);
                        return Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text('Save $kindLabel', style: style),
                            if (amount > 0) ...[
                              const SizedBox(width: 8),
                              Flexible(
                                child: MoneyText(amount, style: style, currencyColor: Colors.white70, currencyCode: _entryCurrency),
                              ),
                            ],
                          ],
                        );
                      },
                    ),
            ),
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        children: [
          AppSegmented<String>(
            segments: const [
              AppSegment('expense', 'Expense'),
              AppSegment('income', 'Income'),
              AppSegment('transfer', 'Transfer'),
            ],
            selected: _selectedAction.type,
            selectedColor: actionColor,
            onChanged: (kind) {
              if (kind == _selectedAction.type) return;
              final id = switch (kind) { 'income' => 'normal_income', 'transfer' => 'normal_transfer', _ => 'normal_expense' };
              final action = MoneyActionConfig.getActionById(id);
              if (action != null) _changeAction(action);
            },
          ),
          const SizedBox(height: 24),

          AmountInput(
            controller: _amountController,
            color: actionColor,
            textAlign: TextAlign.center,
            tone: _selectedAction.type == 'expense' ? MoneyTone.expense : MoneyTone.income,
            currencyCode: _entryCurrency,
            onCurrencyTap: _pickEntryCurrency,
          ),
          if (_entryCurrency != null) ...[
            const SizedBox(height: 6),
            _rateLine(context),
          ],
          const SizedBox(height: 14),
          QuickAmountButtons(
            amounts: const [50, 100, 200, 500],
            currencyCode: _entryCurrency,
            onAmountSelected: _addQuickAmount,
          ),
          const SizedBox(height: 24),

          AppSelectField(
            label: 'Type',
            icon: _selectedAction.icon,
            iconColor: actionColor,
            value: _selectedAction.title,
            onTap: _pickAction,
          ),
          gap,

          if (_selectedAction.requiresCategory) ...[
            CategoryPickerField(
              type: _selectedAction.type == 'income' ? 'income' : 'expense',
              selectedCategoryId: _categoryId,
              onChanged: (val) => setState(() => _categoryId = val),
            ),
            gap,
          ],

          if (_selectedAction.id == 'trading_deposit') ...[
            AccountPickerField(
              label: 'From account',
              selectedAccountId: _accountId,
              onChanged: (val) => setState(() => _accountId = val),
              excludeType: 'trading',
            ),
            gap,
            AccountPickerField(
              label: 'Trading account',
              selectedAccountId: _toAccountId,
              onChanged: (val) => setState(() => _toAccountId = val),
              filterByType: 'trading',
            ),
            gap,
          ] else if (_selectedAction.id == 'trading_withdrawal') ...[
            AccountPickerField(
              label: 'Trading account',
              selectedAccountId: _accountId,
              onChanged: (val) => setState(() => _accountId = val),
              filterByType: 'trading',
            ),
            gap,
            AccountPickerField(
              label: 'To account',
              selectedAccountId: _toAccountId,
              onChanged: (val) => setState(() => _toAccountId = val),
              excludeType: 'trading',
            ),
            gap,
          ] else if (_selectedAction.requiresTradingAccount) ...[
            // Trading profit, loss and charges change the trading account.
            AccountPickerField(
              label: 'Trading account',
              selectedAccountId: _accountId,
              onChanged: (val) => setState(() => _accountId = val),
              filterByType: 'trading',
            ),
            gap,
          ] else ...[
            AccountPickerField(
              label: _selectedAction.requiresToAccount ? 'From account' : 'Account',
              selectedAccountId: _accountId,
              onChanged: (val) => setState(() => _accountId = val),
              excludeType: 'trading',
            ),
            gap,
            if (_selectedAction.requiresToAccount) ...[
              AccountPickerField(
                label: 'To account',
                selectedAccountId: _toAccountId,
                onChanged: (val) => setState(() => _toAccountId = val),
                excludeType: 'trading',
              ),
              gap,
            ],
          ],

          if (_selectedAction.requiresCategory || _selectedAction.id == 'purchase') ...[
            LifeAreaPickerField(
              selectedLifeAreaId: _lifeArea,
              onChanged: (val) => setState(() => _lifeArea = val),
            ),
            const SizedBox(height: 18),
            AppDropdownField<String>(
              key: ValueKey('_needWantType-$_needWantType'), // re-key: initialValue is read once
              initialValue: _needWantType,
              decoration: const InputDecoration(labelText: 'Need or want?'),
              items: NeedWantType.labels.entries.map((e) => DropdownMenuItem(value: e.key, child: Text(e.value))).toList(),
              onChanged: (val) => setState(() => _needWantType = val),
            ),
            const SizedBox(height: 16),
            AppDropdownField<String>(
              key: ValueKey('_spendingNature-$_spendingNature'), // re-key: initialValue is read once
              initialValue: _spendingNature,
              decoration: const InputDecoration(labelText: 'Spending'),
              items: SpendingNature.labels.entries.map((e) => DropdownMenuItem(value: e.key, child: Text(e.value))).toList(),
              onChanged: (val) => setState(() => _spendingNature = val),
            ),
            const SizedBox(height: 18),
          ],

          if (_selectedAction.id == 'purchase') ...[
            TextFormField(
              controller: _itemNameController,
              decoration: const InputDecoration(labelText: 'Item name', prefixIcon: Icon(FluentIcons.tag_24_regular)),
            ),
            gap,
            TextFormField(
              controller: _shopController,
              decoration: const InputDecoration(labelText: 'Shop or merchant', prefixIcon: Icon(FluentIcons.building_shop_24_regular)),
            ),
            gap,
          ],

          // Linked records
          if (_selectedAction.requiresInvestment) ...[
            InvestmentPickerField(selectedInvestmentId: _linkedInvestmentId, onChanged: (val) => setState(() => _linkedInvestmentId = val)),
            gap,
          ],
          if (_selectedAction.requiresTravel) ...[
            TravelPickerField(selectedTravelId: _linkedTravelId, onChanged: (val) => setState(() => _linkedTravelId = val)),
            gap,
          ],
          if (_selectedAction.requiresClient) ...[
            ClientPickerField(selectedClientId: _linkedClientId, onChanged: (val) => setState(() => _linkedClientId = val)),
            gap,
          ],
          if (_selectedAction.requiresProject) ...[
            ProjectPickerField(clientId: _linkedClientId, selectedProjectId: _linkedProjectId, onChanged: (val) => setState(() => _linkedProjectId = val)),
            gap,
          ],
          if (_selectedAction.requiresBill) ...[
            BillPickerField(selectedBillId: _linkedBillId, onChanged: (val) => setState(() => _linkedBillId = val)),
            gap,
          ],
          if (_selectedAction.requiresSubscription) ...[
            SubscriptionPickerField(selectedSubscriptionId: _linkedSubscriptionId, onChanged: (val) => setState(() => _linkedSubscriptionId = val)),
            gap,
          ],
          if (_selectedAction.requiresGoal) ...[
            GoalPickerField(selectedGoalId: _linkedGoalId, onChanged: (val) => setState(() => _linkedGoalId = val)),
            gap,
          ],
          if (_selectedAction.requiresPendingPayment) ...[
            PendingPaymentPickerField(selectedPendingPaymentId: _linkedPendingPaymentId, onChanged: (val) => setState(() => _linkedPendingPaymentId = val)),
            gap,
          ],

          Padding(
            padding: const EdgeInsets.only(left: 4, top: 8, bottom: 8),
            child: Text('When', style: TextStyle(color: colors.textSecondary, fontSize: 13, fontWeight: FontWeight.w700)),
          ),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _dayChip('Today', today),
              _dayChip('Yesterday', yesterday),
              ActionChip(
                avatar: Icon(FluentIcons.calendar_24_regular, size: 18, color: otherDay ? Colors.white : colors.textPrimary),
                label: Text(otherDay ? DateFormat('d MMM yyyy').format(_selectedDate) : 'Pick date'),
                onPressed: _pickDate,
                backgroundColor: otherDay ? colors.primary : colors.surface,
                labelStyle: TextStyle(color: otherDay ? Colors.white : colors.textPrimary, fontWeight: FontWeight.w700),
                side: BorderSide(color: otherDay ? colors.primary : colors.border),
              ),
            ],
          ),
          const SizedBox(height: 20),

          TextFormField(
            controller: _titleController,
            textCapitalization: TextCapitalization.sentences,
            decoration: const InputDecoration(labelText: 'Title (optional)', prefixIcon: Icon(FluentIcons.text_font_24_regular)),
          ),
          if (_currentSuggestion != null) ...[
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: colors.primary.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: colors.primary.withValues(alpha: 0.3)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(FluentIcons.sparkle_24_filled, color: colors.primary, size: 20),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'MoneyPilot suggests: ${_currentSuggestion!.reason}',
                          style: TextStyle(color: colors.textPrimary, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Suggested: '
                    '${_currentSuggestion!.categoryName != null ? '${_currentSuggestion!.categoryName}, ' : ''}'
                    '${_currentSuggestion!.lifeArea != null ? '${_currentSuggestion!.lifeArea}, ' : ''}'
                    '${_currentSuggestion!.needWantType != null ? '${NeedWantType.labels[normalizeNeedWant(_currentSuggestion!.needWantType)] ?? _currentSuggestion!.needWantType}, ' : ''}'
                    '${_currentSuggestion!.moneyAction != null ? 'Action, ' : ''}'
                    '${_currentSuggestion!.accountId != null ? 'Account, ' : ''}'
                    '${_currentSuggestion!.receivedFromName != null ? 'From ${_currentSuggestion!.receivedFromName}, ' : ''}'
                    '${_currentSuggestion!.paidToName != null ? 'To ${_currentSuggestion!.paidToName}, ' : ''}'
                    .replaceAll(RegExp(r', $'), ''),
                    style: TextStyle(color: colors.textSecondary, fontSize: 13),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      TextButton(
                        onPressed: () => setState(() => _currentSuggestion = null),
                        child: Text('Ignore', style: TextStyle(color: colors.textSecondary)),
                      ),
                      const SizedBox(width: 8),
                      FilledButton(onPressed: _applySuggestion, child: const Text('Apply')),
                    ],
                  ),
                ],
              ),
            ),
          ],
          gap,
          TextFormField(
            controller: _noteController,
            textCapitalization: TextCapitalization.sentences,
            decoration: const InputDecoration(labelText: 'Note (optional)', prefixIcon: Icon(FluentIcons.text_description_24_regular)),
            maxLines: 3,
            minLines: 1,
          ),
        ],
      ),
    );
  }
}

/// Asks for "1 [from] = ? [to]".
class _RateDialog extends StatefulWidget {
  final String from;
  final String to;
  final double? initial;
  const _RateDialog({required this.from, required this.to, this.initial});

  @override
  State<_RateDialog> createState() => _RateDialogState();
}

class _RateDialogState extends State<_RateDialog> {
  late final _controller = TextEditingController(text: widget.initial == null ? '' : formatRate(widget.initial!));

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  double? get _value {
    final v = double.tryParse(_controller.text.trim());
    return v != null && v.isFinite && v > 0 ? v : null;
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Exchange rate'),
      content: TextField(
        controller: _controller,
        autofocus: true,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        onChanged: (_) => setState(() {}),
        onSubmitted: (_) {
          if (_value != null) Navigator.pop(context, _value);
        },
        decoration: InputDecoration(prefixText: '1 ${widget.from} = ', suffixText: widget.to),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
        FilledButton(
          onPressed: _value == null ? null : () => Navigator.pop(context, _value),
          child: const Text('Use rate'),
        ),
      ],
    );
  }
}
