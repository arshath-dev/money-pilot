import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:fluentui_system_icons/fluentui_system_icons.dart';
import 'package:uuid/uuid.dart';
import 'package:intl/intl.dart';
import 'package:finance_manager/core/theme/app_colors_extension.dart';
import 'package:finance_manager/core/widgets/app_feedback.dart';
import '../../../data/models/budget_model.dart';
import '../../../data/repositories/providers.dart';
import '../../categories/providers/categories_provider.dart';
import '../providers/budgets_provider.dart';
import '../../../core/widgets/app_dropdown_field.dart';

class AddBudgetScreen extends ConsumerStatefulWidget {
  final String? budgetId;
  const AddBudgetScreen({super.key, this.budgetId});

  @override
  ConsumerState<AddBudgetScreen> createState() => _AddBudgetScreenState();
}

class _AddBudgetScreenState extends ConsumerState<AddBudgetScreen> {
  final _formKey = GlobalKey<FormState>();
  final _limitController = TextEditingController();
  
  DateTime _monthYear = DateTime.now();
  String? _selectedCategoryId;
  String? _selectedLifeArea;
  bool _isLoading = false;
  bool _isInitLoading = false;
  BudgetModel? _existingBudget;

  final List<String> _lifeAreas = ['Health', 'Wealth', 'Relationships', 'Growth']; // Example areas

  @override
  void initState() {
    super.initState();
    if (widget.budgetId != null) {
      _loadBudget();
    }
  }

  Future<void> _loadBudget() async {
    setState(() => _isInitLoading = true);
    try {
      final budget = await ref.read(budgetRepositoryProvider).getBudgetById(widget.budgetId!);
      if (budget != null) {
        _existingBudget = budget;
        _limitController.text = budget.limitAmount.toString();
        _monthYear = DateTime(budget.year, budget.month);
        _selectedCategoryId = budget.categoryId;
        _selectedLifeArea = budget.lifeArea;
      }
    } catch (e) {
      if (mounted) {
        AppFeedback.error(context, title: 'Error', message: 'Failed to load budget');
      }
    } finally {
      if (mounted) {
        setState(() => _isInitLoading = false);
      }
    }
  }

  @override
  void dispose() {
    _limitController.dispose();
    super.dispose();
  }

  void _saveBudget() async {
    if (!_formKey.currentState!.validate()) return;
    
    final limitAmount = double.tryParse(_limitController.text);
    if (limitAmount == null || limitAmount <= 0) {
      AppFeedback.error(context, title: 'Invalid amount', message: 'Please enter a valid amount.');
      return;
    }

    setState(() => _isLoading = true);
    
    try {
      final repo = ref.read(budgetRepositoryProvider);
      if (_existingBudget != null) {
        final updatedBudget = BudgetModel(
          id: _existingBudget!.id,
          month: _monthYear.month,
          year: _monthYear.year,
          categoryId: _selectedCategoryId,
          lifeArea: _selectedLifeArea,
          limitAmount: limitAmount,
          createdAt: _existingBudget!.createdAt,
          updatedAt: DateTime.now(),
          remoteId: _existingBudget!.remoteId,
          syncStatus: _existingBudget!.syncStatus,
          lastSyncedAt: _existingBudget!.lastSyncedAt,
          deletedAt: _existingBudget!.deletedAt,
          deviceId: _existingBudget!.deviceId,
        );
        await repo.updateBudget(updatedBudget);
      } else {
        final budget = BudgetModel(
          id: const Uuid().v4(),
          month: _monthYear.month,
          year: _monthYear.year,
          categoryId: _selectedCategoryId,
          lifeArea: _selectedLifeArea,
          limitAmount: limitAmount,
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        );
        await repo.insertBudget(budget);
      }

      ref.invalidate(budgetsProvider);
      
      if (mounted) {
        AppFeedback.success(context, title: _existingBudget != null ? 'Budget updated' : 'Budget added', message: _existingBudget != null ? 'Your budget has been updated.' : 'Your budget tracking has been setup.');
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

  Future<void> _pickMonthYear() async {
    // simplified for example: just standard date picker focused on month
    final date = await showDatePicker(
      context: context,
      initialDate: _monthYear,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (date != null) {
      setState(() => _monthYear = date);
    }
  }

  @override
  Widget build(BuildContext context) {
    final categoriesAsync = ref.watch(categoriesProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(_existingBudget != null ? 'Edit Budget' : 'Add Budget', style: const TextStyle(fontWeight: FontWeight.w600)),
        centerTitle: true,
      ),
      body: _isInitLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextFormField(
                controller: _limitController,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: InputDecoration(
                  labelText: 'Budget Limit',
                  prefixIcon: const Icon(FluentIcons.money_24_regular),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
                validator: (val) => val == null || val.isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 16),
              
              InkWell(
                onTap: _pickMonthYear,
                borderRadius: BorderRadius.circular(12),
                child: InputDecorator(
                  decoration: InputDecoration(
                    labelText: 'Target Month',
                    prefixIcon: const Icon(FluentIcons.calendar_24_regular),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  child: Text(DateFormat('MMMM yyyy').format(_monthYear)),
                ),
              ),
              const SizedBox(height: 24),
              const Text('Target Scope (Optional, leave blank for General)', style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 16),

              categoriesAsync.when(
                skipLoadingOnReload: true,
                data: (categories) => AppDropdownField<String>(
                  decoration: InputDecoration(
                    labelText: 'Specific Category',
                    prefixIcon: const Icon(FluentIcons.box_24_regular),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  initialValue: _selectedCategoryId,
                  items: [
                    const DropdownMenuItem<String>(value: null, child: Text('None (General)')),
                    ...categories.map((c) => DropdownMenuItem(value: c.id, child: Text(c.name)))
                  ],
                  onChanged: (val) => setState(() {
                    _selectedCategoryId = val;
                    if (val != null) _selectedLifeArea = null; // Mutual exclusivity
                  }),
                ),
                loading: () => const CircularProgressIndicator(),
                error: (e, _) => Text('Error loading categories: $e'),
              ),
              const SizedBox(height: 16),
              
              AppDropdownField<String>(
                decoration: InputDecoration(
                  labelText: 'Life Area',
                  prefixIcon: const Icon(FluentIcons.heart_24_regular),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
                initialValue: _selectedLifeArea,
                items: [
                  const DropdownMenuItem<String>(value: null, child: Text('None (General)')),
                  ..._lifeAreas.map((f) => DropdownMenuItem(value: f, child: Text(f)))
                ],
                onChanged: (val) {
                  setState(() {
                    _selectedLifeArea = val;
                    if (val != null) _selectedCategoryId = null; // Mutual exclusivity
                  });
                },
              ),
              const SizedBox(height: 32),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _saveBudget,
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    backgroundColor: context.appColors.primary,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  child: _isLoading 
                    ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2))
                    : const Text('Save Budget', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
