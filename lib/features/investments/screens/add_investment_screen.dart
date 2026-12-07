import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:fluentui_system_icons/fluentui_system_icons.dart';
import 'package:uuid/uuid.dart';
import 'package:finance_manager/core/theme/app_colors_extension.dart';
import '../../../data/models/investment_model.dart';
import '../../../data/repositories/providers.dart';
import '../providers/investments_provider.dart';
import '../providers/investment_details_provider.dart';
import 'package:finance_manager/core/widgets/app_feedback.dart';
import '../../../core/widgets/app_dropdown_field.dart';

class AddInvestmentScreen extends ConsumerStatefulWidget {
  final String? investmentId;
  const AddInvestmentScreen({super.key, this.investmentId});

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
  InvestmentModel? _existing;

  bool get _isEditing => widget.investmentId != null;

  @override
  void initState() {
    super.initState();
    if (_isEditing) _loadExisting();
  }

  Future<void> _loadExisting() async {
    final inv = await ref.read(investmentRepositoryProvider).getInvestmentById(widget.investmentId!);
    if (!mounted || inv == null) return;
    setState(() {
      _existing = inv;
      _nameController.text = inv.name;
      _amountInvestedController.text = inv.amountInvested.toStringAsFixed(2);
      _currentValueController.text = inv.currentValue.toStringAsFixed(2);
      final t = _typeAliases[inv.type] ?? inv.type;
      if (!_types.contains(t)) _types.add(t); // keep unknown types instead of overwriting them
      _type = t;
    });
  }

  final List<String> _types = ['stocks', 'mutual_funds', 'crypto', 'gold', 'fd', 'real_estate', 'bonds', 'business', 'other'];

  // Older rows / seed data use singular names (see investments_table.dart).
  static const _typeAliases = {'stock': 'stocks', 'mutual_fund': 'mutual_funds'};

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
      final repo = ref.read(investmentRepositoryProvider);
      if (_existing != null) {
        await repo.updateInvestment(_existing!.copyWith(
          name: _nameController.text.trim(),
          type: _type,
          amountInvested: amountInvested,
          currentValue: currentValue ?? amountInvested,
          updatedAt: DateTime.now(),
        ));
        ref.invalidate(investmentDetailsProvider(_existing!.id));
      } else {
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
        await repo.insertInvestment(investment);
      }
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
        title: Text(_isEditing ? 'Edit Investment' : 'Add Investment', style: const TextStyle(fontWeight: FontWeight.w600)),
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
              
              AppDropdownField<String>(
                // initialValue is only read once; re-key so it reflects the
                // investment type after it loads in edit mode.
                key: ValueKey(_type),
                decoration: InputDecoration(
                  labelText: 'Asset Type',
                  prefixIcon: const Icon(FluentIcons.building_24_regular),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
                initialValue: _type,
                items: _types.map((t) => DropdownMenuItem(value: t, child: Text(t.replaceAll('_', ' ').toUpperCase()))).toList(),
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
