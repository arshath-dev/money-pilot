import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:fluentui_system_icons/fluentui_system_icons.dart';
import 'package:uuid/uuid.dart';
import 'package:intl/intl.dart';
import 'package:finance_manager/core/theme/app_colors_extension.dart';
import '../../../data/models/goal_model.dart';
import '../../../data/repositories/providers.dart';
import '../providers/goals_provider.dart';
import 'package:finance_manager/core/widgets/app_feedback.dart';

class AddGoalScreen extends ConsumerStatefulWidget {
  final String? goalId;

  const AddGoalScreen({super.key, this.goalId});

  @override
  ConsumerState<AddGoalScreen> createState() => _AddGoalScreenState();
}

class _AddGoalScreenState extends ConsumerState<AddGoalScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _targetAmountController = TextEditingController();
  final _currentAmountController = TextEditingController();
  
  DateTime _targetDate = DateTime.now().add(const Duration(days: 365));
  bool _isLoading = false;
  GoalModel? _existingGoal;

  @override
  void initState() {
    super.initState();
    if (widget.goalId != null) {
      _loadGoal();
    }
  }

  Future<void> _loadGoal() async {
    setState(() => _isLoading = true);
    final goal = await ref.read(goalRepositoryProvider).getGoalById(widget.goalId!);
    if (goal != null) {
      _existingGoal = goal;
      _nameController.text = goal.name;
      _targetAmountController.text = goal.targetAmount.toString();
      _currentAmountController.text = goal.currentAmount.toString();
      _targetDate = goal.targetDate;
    }
    setState(() => _isLoading = false);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _targetAmountController.dispose();
    _currentAmountController.dispose();
    super.dispose();
  }

  void _saveGoal() async {
    if (!_formKey.currentState!.validate()) return;
    
    final targetAmount = double.tryParse(_targetAmountController.text);
    final currentAmount = double.tryParse(_currentAmountController.text) ?? 0.0;

    if (targetAmount == null || targetAmount <= 0) {
      AppFeedback.error(context, title: 'Invalid input', message: 'Please enter a valid target amount.');
      return;
    }

    setState(() => _isLoading = true);
    
    try {
      final goal = GoalModel(
        id: _existingGoal?.id ?? const Uuid().v4(),
        name: _nameController.text.trim(),
        targetAmount: targetAmount,
        currentAmount: currentAmount,
        targetDate: _targetDate,
        status: currentAmount >= targetAmount ? 'completed' : 'in_progress',
        createdAt: _existingGoal?.createdAt ?? DateTime.now(),
        updatedAt: DateTime.now(),
      );

      if (widget.goalId != null) {
        await ref.read(goalRepositoryProvider).updateGoal(goal);
      } else {
        await ref.read(goalRepositoryProvider).insertGoal(goal);
      }
      ref.invalidate(goalsProvider);
      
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
      initialDate: _targetDate,
      firstDate: DateTime.now(),
      lastDate: DateTime(2100),
    );
    if (date != null) {
      setState(() => _targetDate = date);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.goalId != null ? 'Edit Goal' : 'Add Goal', style: const TextStyle(fontWeight: FontWeight.w600)),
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
                  labelText: 'Goal Name',
                  prefixIcon: const Icon(FluentIcons.target_24_regular),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
                validator: (val) => val == null || val.isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 16),
              
              TextFormField(
                controller: _targetAmountController,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: InputDecoration(
                  labelText: 'Target Amount',
                  prefixIcon: const Icon(FluentIcons.money_24_regular),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
                validator: (val) => val == null || val.isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 16),
              
              TextFormField(
                controller: _currentAmountController,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: InputDecoration(
                  labelText: 'Current Saved Amount (Optional)',
                  prefixIcon: const Icon(FluentIcons.money_24_regular),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
              const SizedBox(height: 16),

              InkWell(
                onTap: _pickDate,
                borderRadius: BorderRadius.circular(12),
                child: InputDecorator(
                  decoration: InputDecoration(
                    labelText: 'Target Date',
                    prefixIcon: const Icon(FluentIcons.calendar_24_regular),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  child: Text(DateFormat.yMMMd().format(_targetDate)),
                ),
              ),
              const SizedBox(height: 32),
              
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _saveGoal,
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    backgroundColor: context.appColors.primary,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  child: _isLoading 
                    ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2))
                    : const Text('Save Goal', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
