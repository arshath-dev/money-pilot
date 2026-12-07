import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:fluentui_system_icons/fluentui_system_icons.dart';
import 'package:uuid/uuid.dart';
import 'package:intl/intl.dart';
import 'package:finance_manager/core/theme/app_colors_extension.dart';
import 'package:finance_manager/core/widgets/app_feedback.dart';
import '../../../data/models/bill_model.dart';
import '../../../data/repositories/providers.dart';
import '../../dashboard/providers/dashboard_provider.dart';
import '../providers/bills_provider.dart';
import '../../../core/widgets/app_dropdown_field.dart';

class AddBillScreen extends ConsumerStatefulWidget {
  final String? billId;
  const AddBillScreen({super.key, this.billId});

  @override
  ConsumerState<AddBillScreen> createState() => _AddBillScreenState();
}

class _AddBillScreenState extends ConsumerState<AddBillScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _amountController = TextEditingController();
  
  DateTime _dueDate = DateTime.now();
  String _frequency = 'monthly';
  bool _reminderEnabled = false;
  String? _selectedAccountId;
  bool _isLoading = false;
  DateTime? _originalCreatedAt;
  String _status = 'pending';

  final List<String> _frequencies = ['weekly', 'monthly', 'quarterly', 'yearly'];

  @override
  void initState() {
    super.initState();
    if (widget.billId != null) {
      _loadBill();
    }
  }

  Future<void> _loadBill() async {
    setState(() => _isLoading = true);
    try {
      final bill = await ref.read(billRepositoryProvider).getBillById(widget.billId!);
      if (bill != null && mounted) {
        setState(() {
          _nameController.text = bill.name;
          _amountController.text = bill.amount.toString();
          _dueDate = bill.dueDate;
          _frequency = bill.frequency;
          _reminderEnabled = bill.reminderEnabled;
          _selectedAccountId = bill.accountId;
          _originalCreatedAt = bill.createdAt;
          _status = bill.status;
        });
      }
    } catch (e) {
      if (mounted) {
        AppFeedback.error(context, title: 'Error', message: 'Failed to load bill details.');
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
    _amountController.dispose();
    super.dispose();
  }

  void _saveBill() async {
    if (!_formKey.currentState!.validate()) return;
    
    final amount = double.tryParse(_amountController.text);
    if (amount == null || amount <= 0 || _selectedAccountId == null) {
      AppFeedback.error(context, title: 'Missing fields', message: 'Please fill all required fields.');
      return;
    }

    setState(() => _isLoading = true);
    
    try {
      final bill = BillModel(
        id: widget.billId ?? const Uuid().v4(),
        name: _nameController.text.trim(),
        amount: amount,
        accountId: _selectedAccountId!,
        dueDate: _dueDate,
        frequency: _frequency,
        reminderEnabled: _reminderEnabled,
        status: _status,
        createdAt: _originalCreatedAt ?? DateTime.now(),
        updatedAt: DateTime.now(),
      );

      if (widget.billId != null) {
        await ref.read(billRepositoryProvider).updateBill(bill);
      } else {
        await ref.read(billRepositoryProvider).insertBill(bill);
      }
      ref.invalidate(billsProvider);
      
      if (mounted) {
        AppFeedback.success(
          context, 
          title: widget.billId != null ? 'Bill updated' : 'Bill added', 
          message: widget.billId != null ? 'Your bill reminder has been updated.' : 'Your bill reminder has been created.',
        );
        context.pop();
      }
    } catch (e) {
      if (mounted) {
        AppFeedback.error(context, title: 'Save failed', message: e.toString());
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _pickDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _dueDate,
      firstDate: DateTime.now(),
      lastDate: DateTime(2100),
    );
    if (date != null) {
      setState(() => _dueDate = date);
    }
  }

  @override
  Widget build(BuildContext context) {
    final accountsAsync = ref.watch(accountsProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.billId != null ? 'Edit Bill' : 'Add Bill', style: const TextStyle(fontWeight: FontWeight.w600)),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextFormField(
                controller: _nameController,
                decoration: InputDecoration(
                  labelText: 'Bill Name',
                  prefixIcon: const Icon(FluentIcons.receipt_24_regular),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
                validator: (val) => val == null || val.isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 16),
              
              TextFormField(
                controller: _amountController,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: InputDecoration(
                  labelText: 'Amount',
                  prefixIcon: const Icon(FluentIcons.money_24_regular),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
                validator: (val) => val == null || val.isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 16),

              accountsAsync.when(
                skipLoadingOnReload: true,
                data: (accounts) => AppDropdownField<String>(
                  decoration: InputDecoration(
                    labelText: 'Account to Pay From',
                    prefixIcon: const Icon(FluentIcons.wallet_24_regular),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  key: ValueKey('_selectedAccountId-$_selectedAccountId'), // re-key: initialValue is read once
                  initialValue: _selectedAccountId,
                  items: accounts.map((a) => DropdownMenuItem(value: a.id, child: Text(a.name))).toList(),
                  onChanged: (val) => setState(() => _selectedAccountId = val),
                ),
                loading: () => const CircularProgressIndicator(),
                error: (e, _) => Text('Error loading accounts: $e'),
              ),
              const SizedBox(height: 16),
              
              AppDropdownField<String>(
                decoration: InputDecoration(
                  labelText: 'Frequency',
                  prefixIcon: const Icon(FluentIcons.arrow_repeat_all_24_regular),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
                key: ValueKey('_frequency-$_frequency'), // re-key: initialValue is read once
                initialValue: _frequency,
                items: _frequencies.map((f) => DropdownMenuItem(value: f, child: Text(f.toUpperCase()))).toList(),
                onChanged: (val) {
                  if (val != null) setState(() => _frequency = val);
                },
              ),
              const SizedBox(height: 16),

              InkWell(
                onTap: _pickDate,
                borderRadius: BorderRadius.circular(12),
                child: InputDecorator(
                  decoration: InputDecoration(
                    labelText: 'Next Due Date',
                    prefixIcon: const Icon(FluentIcons.calendar_24_regular),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  child: Text(DateFormat.yMMMd().format(_dueDate)),
                ),
              ),
              const SizedBox(height: 24),

              SwitchListTile(
                title: const Text('Enable Reminders'),
                value: _reminderEnabled,
                onChanged: (val) => setState(() => _reminderEnabled = val),
                activeThumbColor: context.appColors.primary,
              ),
              
              const SizedBox(height: 32),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _saveBill,
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    backgroundColor: context.appColors.primary,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  child: _isLoading 
                    ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2))
                    : Text(widget.billId != null ? 'Update Bill' : 'Save Bill', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
