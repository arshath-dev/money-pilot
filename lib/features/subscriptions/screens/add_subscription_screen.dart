import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:fluentui_system_icons/fluentui_system_icons.dart';
import 'package:uuid/uuid.dart';
import 'package:intl/intl.dart';
import 'package:finance_manager/core/theme/app_colors_extension.dart';
import '../../../data/models/subscription_model.dart';
import '../../../data/repositories/providers.dart';
import '../../dashboard/providers/dashboard_provider.dart';
import '../providers/subscriptions_provider.dart';
import 'package:finance_manager/core/widgets/app_feedback.dart';
import '../../categories/providers/categories_provider.dart';
import '../../../core/widgets/app_dropdown_field.dart';

class AddSubscriptionScreen extends ConsumerStatefulWidget {
  final String? subscriptionId;

  const AddSubscriptionScreen({super.key, this.subscriptionId});

  @override
  ConsumerState<AddSubscriptionScreen> createState() => _AddSubscriptionScreenState();
}

class _AddSubscriptionScreenState extends ConsumerState<AddSubscriptionScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _amountController = TextEditingController();
  final _noteController = TextEditingController();
  
  DateTime _nextRenewalDate = DateTime.now();
  String _billingCycle = 'monthly';
  String? _selectedAccountId;
  bool _isLoading = false;
  SubscriptionModel? _existingSubscription;

  final List<String> _cycles = ['weekly', 'monthly', 'quarterly', 'yearly'];
  final List<String> _lifeAreas = ['Personal', 'Family', 'Work', 'Health', 'Housing', 'Transportation', 'Leisure', 'Education'];
  final List<String> _needWantTypes = ['Need', 'Want', 'Saving', 'Investing'];

  String? _selectedCategoryId;
  String? _selectedLifeArea;
  String? _selectedNeedWantType;
  DateTime _startDate = DateTime.now();

  @override
  void initState() {
    super.initState();
    if (widget.subscriptionId != null) {
      _loadSubscription();
    }
  }

  Future<void> _loadSubscription() async {
    setState(() => _isLoading = true);
    try {
      final sub = await ref.read(subscriptionRepositoryProvider).getSubscriptionById(widget.subscriptionId!);
      if (sub != null && mounted) {
        setState(() {
          _existingSubscription = sub;
          _nameController.text = sub.name;
          _amountController.text = sub.amount.toString();
          if (sub.note != null) _noteController.text = sub.note!;
          _nextRenewalDate = sub.nextRenewalDate;
          _billingCycle = sub.billingCycle;
          _selectedAccountId = sub.accountId;
          _selectedCategoryId = sub.categoryId;
          _selectedLifeArea = sub.lifeArea;
          _selectedNeedWantType = sub.needWantType;
          if (sub.startDate != null) _startDate = sub.startDate!;
        });
      }
    } catch (e) {
      if (mounted) {
        AppFeedback.error(context, title: 'Error', message: 'Failed to load subscription details.');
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
    _noteController.dispose();
    super.dispose();
  }

  void _saveSubscription() async {
    if (!_formKey.currentState!.validate()) return;
    
    final amount = double.tryParse(_amountController.text);
    if (amount == null || amount <= 0 || _selectedAccountId == null) {
      AppFeedback.error(context, title: 'Invalid input', message: 'Please fill all required fields.');
      return;
    }

    setState(() => _isLoading = true);
    
    try {
      final isEditing = _existingSubscription != null;
      final sub = SubscriptionModel(
        id: isEditing ? _existingSubscription!.id : const Uuid().v4(),
        name: _nameController.text.trim(),
        amount: amount,
        accountId: _selectedAccountId!,
        nextRenewalDate: _nextRenewalDate,
        billingCycle: _billingCycle,
        status: isEditing ? _existingSubscription!.status : 'active',
        note: _noteController.text.isEmpty ? null : _noteController.text,
        categoryId: _selectedCategoryId,
        lifeArea: _selectedLifeArea,
        needWantType: _selectedNeedWantType,
        startDate: _startDate,
        createdAt: isEditing ? _existingSubscription!.createdAt : DateTime.now(),
        updatedAt: DateTime.now(),
      );

      if (isEditing) {
        await ref.read(subscriptionRepositoryProvider).updateSubscription(sub);
      } else {
        await ref.read(subscriptionRepositoryProvider).insertSubscription(sub);
      }
      ref.invalidate(subscriptionsProvider);
      
      if (mounted) {
        context.pop();
      }
    } catch (e) {
      if (mounted) {
        AppFeedback.error(context, title: 'Action failed', message: e.toString());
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
      initialDate: _nextRenewalDate,
      firstDate: DateTime.now(),
      lastDate: DateTime(2100),
    );
    if (date != null) {
      setState(() => _nextRenewalDate = date);
    }
  }

  Future<void> _pickStartDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _startDate,
      firstDate: DateTime(2000),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (date != null) {
      setState(() => _startDate = date);
    }
  }

  @override
  Widget build(BuildContext context) {
    final accountsAsync = ref.watch(accountsProvider);
    final categoriesAsync = ref.watch(categoriesProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.subscriptionId != null ? 'Edit Subscription' : 'Add Subscription', style: const TextStyle(fontWeight: FontWeight.w600)),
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
                  labelText: 'Subscription Name',
                  prefixIcon: const Icon(FluentIcons.calendar_24_regular),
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
                  labelText: 'Billing Cycle',
                  prefixIcon: const Icon(FluentIcons.arrow_repeat_all_24_regular),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
                key: ValueKey('_billingCycle-$_billingCycle'), // re-key: initialValue is read once
                initialValue: _billingCycle,
                items: _cycles.map((f) => DropdownMenuItem(value: f, child: Text(f.toUpperCase()))).toList(),
                onChanged: (val) {
                  if (val != null) setState(() => _billingCycle = val);
                },
              ),
              const SizedBox(height: 16),

              InkWell(
                onTap: _pickDate,
                borderRadius: BorderRadius.circular(12),
                child: InputDecorator(
                  decoration: InputDecoration(
                    labelText: 'Next Renewal Date',
                    prefixIcon: const Icon(FluentIcons.calendar_24_regular),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  child: Text(DateFormat.yMMMd().format(_nextRenewalDate)),
                ),
              ),
              const SizedBox(height: 16),

              InkWell(
                onTap: _pickStartDate,
                borderRadius: BorderRadius.circular(12),
                child: InputDecorator(
                  decoration: InputDecoration(
                    labelText: 'Start Date',
                    prefixIcon: const Icon(FluentIcons.calendar_play_24_regular),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  child: Text(DateFormat.yMMMd().format(_startDate)),
                ),
              ),
              const SizedBox(height: 16),

              categoriesAsync.when(
                skipLoadingOnReload: true,
                data: (categories) => AppDropdownField<String>(
                  decoration: InputDecoration(
                    labelText: 'Category',
                    prefixIcon: const Icon(FluentIcons.folder_24_regular),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  key: ValueKey('_selectedCategoryId-$_selectedCategoryId'), // re-key: initialValue is read once
                  initialValue: _selectedCategoryId,
                  items: categories.map((c) => DropdownMenuItem(value: c.id, child: Text(c.name))).toList(),
                  onChanged: (val) => setState(() => _selectedCategoryId = val),
                ),
                loading: () => const CircularProgressIndicator(),
                error: (e, _) => Text('Error loading categories: $e'),
              ),
              const SizedBox(height: 16),

              AppDropdownField<String>(
                decoration: InputDecoration(
                  labelText: 'Life Area',
                  prefixIcon: const Icon(FluentIcons.earth_24_regular),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
                key: ValueKey('_selectedLifeArea-$_selectedLifeArea'), // re-key: initialValue is read once
                initialValue: _selectedLifeArea,
                items: _lifeAreas.map((f) => DropdownMenuItem(value: f, child: Text(f))).toList(),
                onChanged: (val) {
                  if (val != null) setState(() => _selectedLifeArea = val);
                },
              ),
              const SizedBox(height: 16),

              AppDropdownField<String>(
                decoration: InputDecoration(
                  labelText: 'Need/Want',
                  prefixIcon: const Icon(FluentIcons.target_24_regular),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
                key: ValueKey('_selectedNeedWantType-$_selectedNeedWantType'), // re-key: initialValue is read once
                initialValue: _selectedNeedWantType,
                items: _needWantTypes.map((f) => DropdownMenuItem(value: f, child: Text(f))).toList(),
                onChanged: (val) {
                  if (val != null) setState(() => _selectedNeedWantType = val);
                },
              ),
              const SizedBox(height: 16),

              TextFormField(
                controller: _noteController,
                maxLines: 2,
                decoration: InputDecoration(
                  labelText: 'Note (Optional)',
                  prefixIcon: const Icon(FluentIcons.note_24_regular),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
              
              const SizedBox(height: 32),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _saveSubscription,
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    backgroundColor: context.appColors.primary,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  child: _isLoading 
                    ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2))
                    : Text(widget.subscriptionId != null ? 'Update Subscription' : 'Save Subscription', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
