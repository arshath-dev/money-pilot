import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:fluentui_system_icons/fluentui_system_icons.dart';
import 'package:uuid/uuid.dart';
import 'package:finance_manager/core/theme/app_colors_extension.dart';
import '../../../data/models/investment_model.dart';
import '../../../data/repositories/providers.dart';
import '../providers/investments_provider.dart';
import 'package:finance_manager/core/widgets/app_feedback.dart';

class AddInvestmentScreen extends ConsumerStatefulWidget {
  const AddInvestmentScreen({super.key});

  @override
  ConsumerState<AddInvestmentScreen> createState() => _AddInvestmentScreenState();
}

class _AddInvestmentScreenState extends ConsumerState<AddInvestmentScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _amountInvestedController = TextEditingController();
  final _currentValueController = TextEditingController();
  
  String _type = 'stocks';
  bool _isLoading = false;

  final List<String> _types = ['stocks', 'crypto', 'real_estate', 'mutual_funds', 'bonds', 'other'];

  @override
  void dispose() {
    _nameController.dispose();
    _amountInvestedController.dispose();
    _currentValueController.dispose();
    super.dispose();
  }

  void _saveInvestment() async {
    if (!_formKey.currentState!.validate()) return;
    
    final amountInvested = double.tryParse(_amountInvestedController.text);
    final currentValue = double.tryParse(_currentValueController.text) ?? amountInvested;

    if (amountInvested == null || amountInvested <= 0) {
      AppFeedback.error(context, title: 'Invalid input', message: 'Please enter a valid amount invested.');
      return;
    }

    setState(() => _isLoading = true);
    
    try {
      final investment = InvestmentModel(
        id: const Uuid().v4(),
        name: _nameController.text.trim(),
        type: _type,
        amountInvested: amountInvested,
        currentValue: currentValue ?? amountInvested,
        status: 'active',
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      await ref.read(investmentRepositoryProvider).insertInvestment(investment);
      ref.invalidate(investmentsProvider);
      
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Add Investment', style: TextStyle(fontWeight: FontWeight.w600)),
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
                  labelText: 'Investment Name',
                  prefixIcon: const Icon(FluentIcons.briefcase_24_regular),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
                validator: (val) => val == null || val.isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 16),
              
              DropdownButtonFormField<String>(
                decoration: InputDecoration(
                  labelText: 'Asset Type',
                  prefixIcon: const Icon(FluentIcons.building_24_regular),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
                initialValue: _type,
                items: _types.map((t) => DropdownMenuItem(value: t, child: Text(t.toUpperCase()))).toList(),
                onChanged: (val) {
                  if (val != null) setState(() => _type = val);
                },
              ),
              const SizedBox(height: 16),

              TextFormField(
                controller: _amountInvestedController,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: InputDecoration(
                  labelText: 'Amount Invested',
                  prefixIcon: const Icon(FluentIcons.money_24_regular),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
                validator: (val) => val == null || val.isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 16),
              
              TextFormField(
                controller: _currentValueController,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: InputDecoration(
                  labelText: 'Current Value (Optional)',
                  helperText: 'Leave blank if same as amount invested',
                  prefixIcon: const Icon(FluentIcons.money_24_regular),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
              const SizedBox(height: 32),
              
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _saveInvestment,
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    backgroundColor: context.appColors.primary,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  child: _isLoading 
                    ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2))
                    : const Text('Save Investment', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
