import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:fluentui_system_icons/fluentui_system_icons.dart';
import 'package:uuid/uuid.dart';
import '../../../core/theme/app_colors_extension.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../core/widgets/amount_input.dart';
import '../../../core/widgets/app_feedback.dart';
import '../../../core/widgets/pickers/account_picker_field.dart';
import '../../../core/widgets/pickers/category_picker_field.dart';
import '../../../data/models/transaction_model.dart';
import '../../../data/repositories/providers.dart';
import '../../pending/providers/pending_payments_provider.dart';
import '../../business/providers/clients_provider.dart';
import '../../travel/providers/travel_providers.dart';
import '../providers/people_money_provider.dart';
import '../../transactions/providers/transactions_provider.dart';
import '../../dashboard/providers/dashboard_provider.dart';
import '../../analytics/providers/analytics_provider.dart';
import '../../business/providers/business_analytics_provider.dart';
import '../../forecast/providers/forecast_provider.dart';
import '../../calendar/providers/spending_calendar_provider.dart';
import 'package:intl/intl.dart';

class AddReceivedMoneyScreen extends ConsumerStatefulWidget {
  const AddReceivedMoneyScreen({super.key});

  @override
  ConsumerState<AddReceivedMoneyScreen> createState() => _AddReceivedMoneyScreenState();
}

class _AddReceivedMoneyScreenState extends ConsumerState<AddReceivedMoneyScreen> {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  final _nameController = TextEditingController();
  final _noteController = TextEditingController();
  
  String? _accountId;
  String? _categoryId;
  DateTime _date = DateTime.now();
  
  String _moneyType = 'Repayment';
  String _receivedFromType = 'friend';
  
  String? _linkedPendingPaymentId;
  String? _linkedClientId;
  String? _linkedTravelId;

  final List<String> _moneyTypes = [
    'Repayment', 'Split received', 'Travel split', 'Family support', 
    'Gift', 'Client payment', 'Refund', 'Other income'
  ];

  final Map<String, String> _typeMap = {
    'friend': 'Friend',
    'family': 'Family',
    'client': 'Client',
    'travel_member': 'Travel Member',
    'roommate': 'Roommate',
    'repayment': 'Repayment',
    'gift': 'Gift',
    'other': 'Other'
  };

  @override
  void dispose() {
    _amountController.dispose();
    _nameController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final d = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (d != null) setState(() => _date = d);
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_accountId == null) {
      AppFeedback.error(context, title: 'Error', message: 'Please select a receiving account');
      return;
    }

    final amountText = _amountController.text.replaceAll(RegExp(r'[^0-9.]'), '');
    final amount = double.tryParse(amountText) ?? 0.0;
    if (amount <= 0) {
      AppFeedback.error(context, title: 'Error', message: 'Amount must be greater than 0');
      return;
    }

    // Money Type Mapping
    String moneyAction = 'normal_income';
    switch (_moneyType) {
      case 'Repayment':
      case 'Split received':
      case 'Family support':
      case 'Gift':
      case 'Other income':
        moneyAction = 'normal_income';
        break;
      case 'Travel split':
        moneyAction = 'travel_split_received';
        break;
      case 'Client payment':
        moneyAction = 'client_payment';
        break;
      case 'Refund':
        moneyAction = _linkedTravelId != null ? 'travel_refund' : 'normal_income';
        break;
    }

    final repo = ref.read(transactionRepositoryProvider);

    try {
      if (_linkedPendingPaymentId != null) {
        // Pending Settlement Flow
        final txn = TransactionModel(
          id: const Uuid().v4(),
          title: _noteController.text.isNotEmpty ? _noteController.text : 'Pending Payment Settled',
          type: 'income',
          amount: amount,
          accountId: _accountId!,
          date: _date,
          note: _noteController.text,
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
          moneyAction: moneyAction,
          receivedFromName: _nameController.text.isEmpty ? null : _nameController.text,
          receivedFromType: _receivedFromType,
          linkedClientId: _linkedClientId,
          linkedTravelId: _linkedTravelId,
        );

        await repo.settlePendingPayment(_linkedPendingPaymentId!, txn);
      } else {
        // Normal Income Flow
        final txn = TransactionModel(
          id: const Uuid().v4(),
          title: _noteController.text.isNotEmpty ? _noteController.text : 'Received Money',
          type: 'income',
          amount: amount,
          accountId: _accountId!,
          categoryId: _categoryId,
          date: _date,
          note: _noteController.text,
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
          moneyAction: moneyAction,
          receivedFromName: _nameController.text.isEmpty ? null : _nameController.text,
          receivedFromType: _receivedFromType,
          linkedClientId: _linkedClientId,
          linkedTravelId: _linkedTravelId,
        );

        await repo.insertTransactionWithBalanceUpdate(txn);
      }

      // Invalidate Providers
      ref.invalidate(peopleMoneyProvider);
      ref.invalidate(peopleMoneySummaryProvider);
      ref.invalidate(transactionsProvider);
      ref.invalidate(accountsProvider);
      ref.invalidate(analyticsProvider);
      // We don't have incomeCalendarProvider anymore? Just spendingCalendarProvider
      ref.invalidate(spendingCalendarProvider); 
      ref.invalidate(forecastProvider);
      ref.invalidate(pendingPaymentsProvider);
      if (_linkedClientId != null) {
        ref.invalidate(businessAnalyticsProvider);
      }
      if (_linkedTravelId != null) {
        ref.invalidate(travelsStreamProvider);
      }

      if (mounted) {
        AppFeedback.success(context, title: 'Success', message: 'Money received recorded successfully');
        if (mounted) context.pop();
      }
    } catch (e) {
      if (mounted) {
        AppFeedback.error(context, title: 'Error', message: 'Could not record money received');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return Scaffold(
      backgroundColor: colors.background,
      appBar: AppBar(
        backgroundColor: colors.surface,
        title: const Text('Add Received Money'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('Amount', style: TextStyle(color: colors.textSecondary)),
              const SizedBox(height: 8),
              AmountInput(
                controller: _amountController,
                color: colors.income,
              ),
              const SizedBox(height: 24),
              
              Text('Received From', style: TextStyle(color: colors.textSecondary)),
              const SizedBox(height: 8),
              TextFormField(
                controller: _nameController,
                decoration: InputDecoration(
                  hintText: 'Name (e.g. Rahul)',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
                  prefixIcon: const Icon(FluentIcons.person_24_regular),
                ),
                validator: (val) {
                  if (_linkedPendingPaymentId == null && _linkedClientId == null && (val == null || val.isEmpty)) {
                    return 'Please enter who sent this money';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              
              DropdownButtonFormField<String>(
                initialValue: _receivedFromType,
                decoration: InputDecoration(
                  labelText: 'Relationship / Type',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
                  prefixIcon: const Icon(FluentIcons.people_24_regular),
                ),
                items: _typeMap.entries.map((e) => DropdownMenuItem(value: e.key, child: Text(e.value))).toList(),
                onChanged: (val) => setState(() => _receivedFromType = val ?? 'friend'),
              ),
              const SizedBox(height: 16),
              
              DropdownButtonFormField<String>(
                initialValue: _moneyType,
                decoration: InputDecoration(
                  labelText: 'Money Type',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
                  prefixIcon: const Icon(FluentIcons.money_24_regular),
                ),
                items: _moneyTypes.map((type) => DropdownMenuItem(value: type, child: Text(type))).toList(),
                onChanged: (val) {
                  setState(() {
                    _moneyType = val ?? 'Repayment';
                    if (_moneyType == 'Client payment') _receivedFromType = 'client';
                    if (_moneyType == 'Travel split') _receivedFromType = 'travel_member';
                    if (_moneyType == 'Family support') _receivedFromType = 'family';
                    if (_moneyType == 'Gift') _receivedFromType = 'gift';
                    if (_moneyType == 'Repayment') _receivedFromType = 'repayment';
                  });
                },
              ),
              const SizedBox(height: 24),

              Text('Receiving Account', style: TextStyle(color: colors.textSecondary)),
              const SizedBox(height: 8),
              AccountPickerField(
                selectedAccountId: _accountId,
                onChanged: (val) => setState(() => _accountId = val),
              ),
              const SizedBox(height: 16),

              InkWell(
                onTap: _pickDate,
                borderRadius: BorderRadius.circular(16),
                child: InputDecorator(
                  decoration: InputDecoration(
                    labelText: 'Date',
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
                    prefixIcon: const Icon(FluentIcons.calendar_ltr_24_regular),
                  ),
                  child: Text(
                    DateFormat.yMMMd().format(_date),
                    style: TextStyle(color: colors.textPrimary, fontSize: 16),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              
              // Optional Links
              ExpansionTile(
                title: const Text('Link to Pending / Trip / Client'),
                leading: const Icon(FluentIcons.link_24_regular),
                childrenPadding: const EdgeInsets.all(16),
                children: [
                  _buildPendingSelector(),
                  const SizedBox(height: 16),
                  _buildClientSelector(),
                  const SizedBox(height: 16),
                  _buildTravelSelector(),
                ],
              ),
              
              const SizedBox(height: 16),
              CategoryPickerField(
                selectedCategoryId: _categoryId,
                type: 'income',
                onChanged: (val) => setState(() => _categoryId = val),
              ),
              const SizedBox(height: 16),
              
              TextFormField(
                controller: _noteController,
                decoration: InputDecoration(
                  labelText: 'Note (Optional)',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
                  prefixIcon: const Icon(FluentIcons.text_description_24_regular),
                ),
                maxLines: 2,
              ),
              const SizedBox(height: 40),
              
              FilledButton(
                onPressed: _submit,
                style: FilledButton.styleFrom(
                  backgroundColor: colors.primary,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
                child: const Text('Save Received Money', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              ),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPendingSelector() {
    final pendingAsync = ref.watch(pendingPaymentsProvider);
    return pendingAsync.when(
      data: (payments) {
        final expected = payments.where((p) => p.type == 'receivable' && (p.remainingAmount ?? p.amount) > 0).toList();
        return DropdownButtonFormField<String?>(
          initialValue: _linkedPendingPaymentId,
          decoration: InputDecoration(
            labelText: 'Settle Expected Payment (Optional)',
            helperText: 'Leave as "None" for gifts or new income',
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
          ),
          items: [
            const DropdownMenuItem(value: null, child: Text('None')),
            ...expected.map((p) => DropdownMenuItem(
              value: p.id,
              child: Text('${p.personOrClient} - ${CurrencyFormatter.format(p.remainingAmount ?? p.amount)}'),
            )),
          ],
          onChanged: (val) {
            setState(() {
              _linkedPendingPaymentId = val;
              if (val != null) {
                final p = expected.firstWhere((p) => p.id == val);
                if (_nameController.text.isEmpty) {
                  _nameController.text = p.personOrClient;
                }
              }
            });
          },
        );
      },
      loading: () => const CircularProgressIndicator(),
      error: (_, __) => const Text('Error loading pending payments'),
    );
  }

  Widget _buildClientSelector() {
    final clientsAsync = ref.watch(clientsProvider);
    return clientsAsync.when(
      data: (clients) {
        return DropdownButtonFormField<String?>(
          initialValue: _linkedClientId,
          decoration: InputDecoration(
            labelText: 'Link Client',
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
          ),
          items: [
            const DropdownMenuItem(value: null, child: Text('None')),
            ...clients.map((c) => DropdownMenuItem(value: c.id, child: Text(c.name))),
          ],
          onChanged: (val) {
            setState(() {
              _linkedClientId = val;
              if (val != null) {
                _receivedFromType = 'client';
                _moneyType = 'Client payment';
              }
            });
          },
        );
      },
      loading: () => const SizedBox(),
      error: (_, __) => const SizedBox(),
    );
  }

  Widget _buildTravelSelector() {
    final travelAsync = ref.watch(travelsStreamProvider);
    return travelAsync.when(
      data: (travels) {
        return DropdownButtonFormField<String?>(
          initialValue: _linkedTravelId,
          decoration: InputDecoration(
            labelText: 'Link Travel',
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
          ),
          items: [
            const DropdownMenuItem(value: null, child: Text('None')),
            ...travels.map((t) => DropdownMenuItem(value: t.id, child: Text(t.title))),
          ],
          onChanged: (val) {
            setState(() {
              _linkedTravelId = val;
              if (val != null) {
                _receivedFromType = 'travel_member';
                _moneyType = 'Travel split';
              }
            });
          },
        );
      },
      loading: () => const SizedBox(),
      error: (_, __) => const SizedBox(),
    );
  }
}
