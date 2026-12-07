import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:fluentui_system_icons/fluentui_system_icons.dart';
import 'package:intl/intl.dart';

import '../../../core/theme/app_colors_extension.dart';
import '../../../core/widgets/amount_input.dart';
import '../../../core/widgets/app_feedback.dart';
import '../../../core/widgets/pickers/account_picker_field.dart';
import '../../../core/widgets/pickers/pending_payment_picker_field.dart';
import '../../../core/widgets/pickers/client_picker_field.dart';
import '../../../core/widgets/pickers/travel_picker_field.dart';
import '../services/people_money_service.dart';

import '../../pending/providers/pending_payments_provider.dart';
import '../providers/people_money_provider.dart';
import '../../transactions/providers/transactions_provider.dart';
import '../../dashboard/providers/dashboard_provider.dart';
import '../../analytics/providers/analytics_provider.dart';
import '../../forecast/providers/forecast_provider.dart';
import '../../calendar/providers/spending_calendar_provider.dart';
import '../../../core/widgets/app_dropdown_field.dart';

class AddPeopleMoneyScreen extends ConsumerStatefulWidget {
  const AddPeopleMoneyScreen({super.key});

  @override
  ConsumerState<AddPeopleMoneyScreen> createState() => _AddPeopleMoneyScreenState();
}

class _AddPeopleMoneyScreenState extends ConsumerState<AddPeopleMoneyScreen> {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  final _nameController = TextEditingController();
  final _noteController = TextEditingController();

  String? _accountId;
  DateTime _date = DateTime.now();
  DateTime? _dueDate;

  String _relationship = 'friend';
  String _direction = 'gave_me';
  String _moneyNature = 'support';
  String _repaymentStatus = 'not_required';

  String? _linkedPendingPaymentId;
  String? _linkedClientId;
  String? _linkedTravelId;

  final Map<String, String> _directions = {
    'gave_me': 'They gave me money',
    'i_gave': 'I gave them money',
    'they_owe': 'They owe me',
    'i_owe': 'I owe them',
  };

  final Map<String, String> _relationships = {
    'father': 'Father',
    'mother': 'Mother',
    'family': 'Family',
    'girlfriend': 'Girlfriend',
    'friend': 'Friend',
    'roommate': 'Roommate',
    'client': 'Client',
    'other': 'Other',
  };

  final Map<String, String> _moneyNatures = {
    'support': 'Support',
    'gift': 'Gift',
    'borrowed': 'Borrowed',
    'temporary_help': 'Temporary Help',
    'repayment': 'Repayment',
    'split_received': 'Split Received',
    'travel_split': 'Travel Split',
    'client_payment': 'Client Payment',
    'other': 'Other',
  };

  final List<String> _repaymentKeys = [
    'not_required',
    'repayable',
    'uncertain',
  ];

  String _getRepaymentText(String key) {
    if (key == 'not_required') return 'No, not required';
    if (key == 'uncertain') return 'Not sure yet';
    if (_direction == 'gave_me' || _direction == 'they_owe') {
      return 'Yes, I need to repay';
    } else {
      return 'Yes, they need to repay';
    }
  }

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

  Future<void> _pickDueDate() async {
    final d = await showDatePicker(
      context: context,
      initialDate: _dueDate ?? DateTime.now().add(const Duration(days: 30)),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (d != null) setState(() => _dueDate = d);
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_accountId == null) {
      AppFeedback.error(context, title: 'Error', message: 'Please select an account');
      return;
    }

    final amountText = _amountController.text.replaceAll(RegExp(r'[^0-9.]'), '');
    final amount = double.tryParse(amountText) ?? 0.0;
    if (amount <= 0) {
      AppFeedback.error(context, title: 'Error', message: 'Amount must be greater than 0');
      return;
    }

    if (_nameController.text.trim().isEmpty) {
      AppFeedback.error(context, title: 'Error', message: 'Please enter a person name');
      return;
    }

    if (_moneyNature == 'repayment' && _linkedPendingPaymentId == null) {
      AppFeedback.error(context, title: 'Error', message: 'Please select a pending payment to settle');
      return;
    }
    if (_moneyNature == 'client_payment' && _linkedClientId == null) {
      AppFeedback.error(context, title: 'Error', message: 'Please select a client');
      return;
    }
    if (_moneyNature == 'travel_split' && _linkedTravelId == null) {
      AppFeedback.error(context, title: 'Error', message: 'Please select a travel trip');
      return;
    }

    try {
      await ref.read(peopleMoneyServiceProvider).addPeopleMoney(
        direction: _direction,
        personName: _nameController.text.trim(),
        personType: _relationship,
        moneyNature: _moneyNature,
        amount: amount,
        accountId: _accountId!,
        date: _date,
        repaymentStatus: _repaymentStatus,
        dueDate: _repaymentStatus == 'repayable' ? _dueDate : null,
        note: _noteController.text.trim(),
        linkedPendingPaymentId: _moneyNature == 'repayment' ? _linkedPendingPaymentId : null,
        linkedClientId: _moneyNature == 'client_payment' ? _linkedClientId : null,
        linkedTravelId: _moneyNature == 'travel_split' ? _linkedTravelId : null,
      );

      ref.invalidate(peopleLedgerProvider);
      ref.invalidate(peopleMoneySummaryProvider);
      ref.invalidate(transactionsProvider);
      ref.invalidate(accountsProvider);
      ref.invalidate(analyticsProvider);
      ref.invalidate(spendingCalendarProvider); 
      ref.invalidate(forecastProvider);
      ref.invalidate(pendingPaymentsProvider);

      if (mounted) {
        AppFeedback.success(context, title: 'Success', message: 'Money record added successfully');
        if (mounted) context.pop();
      }
    } catch (e) {
      if (mounted) {
        AppFeedback.error(context, title: 'Error', message: 'Could not record money');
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
        title: const Text('Add People Money'),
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
                color: colors.primary,
              ),
              const SizedBox(height: 24),
              
              Text('Person Name', style: TextStyle(color: colors.textSecondary)),
              const SizedBox(height: 8),
              TextFormField(
                controller: _nameController,
                decoration: InputDecoration(
                  hintText: 'Name (e.g. Rahul)',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
                  prefixIcon: const Icon(FluentIcons.person_24_regular),
                ),
                validator: (val) {
                  if (val == null || val.trim().isEmpty) {
                    return 'Please enter a name';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              
              AppDropdownField<String>(
                initialValue: _relationship,
                decoration: InputDecoration(
                  labelText: 'Relationship',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
                  prefixIcon: const Icon(FluentIcons.people_24_regular),
                ),
                items: _relationships.entries
                    .map((e) => DropdownMenuItem(value: e.key, child: Text(e.value)))
                    .toList(),
                onChanged: (val) {
                  if (val != null) setState(() => _relationship = val);
                },
              ),
              const SizedBox(height: 24),

              Text('Direction', style: TextStyle(color: colors.textSecondary, fontSize: 16, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _directions.entries.map((e) {
                  final isSelected = _direction == e.key;
                  return ChoiceChip(
                    label: Text(e.value),
                    selected: isSelected,
                    onSelected: (selected) {
                      if (selected) setState(() => _direction = e.key);
                    },
                  );
                }).toList(),
              ),
              const SizedBox(height: 24),
              
              AppDropdownField<String>(
                initialValue: _moneyNature,
                decoration: InputDecoration(
                  labelText: 'Money Type',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
                  prefixIcon: const Icon(FluentIcons.money_24_regular),
                ),
                items: _moneyNatures.entries
                    .map((e) => DropdownMenuItem(value: e.key, child: Text(e.value)))
                    .toList(),
                onChanged: (val) {
                  if (val != null) setState(() => _moneyNature = val);
                },
              ),
              const SizedBox(height: 24),

              if (_moneyNature == 'repayment') ...[
                PendingPaymentPickerField(
                  selectedPendingPaymentId: _linkedPendingPaymentId,
                  onChanged: (val) => setState(() => _linkedPendingPaymentId = val),
                ),
                const SizedBox(height: 24),
              ],
              if (_moneyNature == 'client_payment') ...[
                ClientPickerField(
                  selectedClientId: _linkedClientId,
                  onChanged: (val) => setState(() => _linkedClientId = val),
                ),
                const SizedBox(height: 24),
              ],
              if (_moneyNature == 'travel_split') ...[
                TravelPickerField(
                  selectedTravelId: _linkedTravelId,
                  onChanged: (val) => setState(() => _linkedTravelId = val),
                ),
                const SizedBox(height: 24),
              ],


              Text('Repayment', style: TextStyle(color: colors.textSecondary, fontSize: 16, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _repaymentKeys.map((key) {
                  final isSelected = _repaymentStatus == key;
                  return ChoiceChip(
                    label: Text(_getRepaymentText(key)),
                    selected: isSelected,
                    onSelected: (selected) {
                      if (selected) setState(() => _repaymentStatus = key);
                    },
                  );
                }).toList(),
              ),
              const SizedBox(height: 16),

              if (_repaymentStatus == 'repayable') ...[
                InkWell(
                  onTap: _pickDueDate,
                  borderRadius: BorderRadius.circular(16),
                  child: InputDecorator(
                    decoration: InputDecoration(
                      labelText: 'Due Date',
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
                      prefixIcon: const Icon(FluentIcons.calendar_clock_24_regular),
                    ),
                    child: Text(
                      _dueDate != null ? DateFormat.yMMMd().format(_dueDate!) : 'Select due date',
                      style: TextStyle(color: colors.textPrimary, fontSize: 16),
                    ),
                  ),
                ),
                const SizedBox(height: 24),
              ],

              Text('Account', style: TextStyle(color: colors.textSecondary)),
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
                child: const Text('Save Record', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              ),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }
}
