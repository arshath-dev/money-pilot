import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';
import '../../../core/theme/app_colors_extension.dart';
import '../../../core/widgets/amount_input.dart';
import '../../../data/models/travel_model.dart';
import '../../../data/repositories/providers.dart';
import '../providers/travel_providers.dart';
import '../../../core/widgets/app_dropdown_field.dart';

class AddTravelScreen extends ConsumerStatefulWidget {
  const AddTravelScreen({super.key});

  @override
  ConsumerState<AddTravelScreen> createState() => _AddTravelScreenState();
}

class _AddTravelScreenState extends ConsumerState<AddTravelScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _destinationController = TextEditingController();
  final _budgetController = TextEditingController();
  final _peopleController = TextEditingController(text: '1');
  final _noteController = TextEditingController();
  
  String _tripType = 'other';
  DateTime _startDate = DateTime.now();
  DateTime _endDate = DateTime.now().add(const Duration(days: 3));
  bool _isLoading = false;

  @override
  void dispose() {
    _titleController.dispose();
    _destinationController.dispose();
    _budgetController.dispose();
    _peopleController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  void _save() async {
    if (!_formKey.currentState!.validate()) return;
    
    final amountText = _budgetController.text.replaceAll(',', '');
    final budgetAmount = double.tryParse(amountText) ?? 0.0;
    final peopleCount = int.tryParse(_peopleController.text) ?? 1;

    if (_startDate.isAfter(_endDate)) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: const Text('End date must be after start date'), backgroundColor: context.appColors.expense),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final travel = TravelModel(
        id: const Uuid().v4(),
        title: _titleController.text.trim(),
        destination: _destinationController.text.trim(),
        tripType: _tripType,
        startDate: _startDate,
        endDate: _endDate,
        budgetAmount: budgetAmount,
        peopleCount: peopleCount,
        status: 'upcoming',
        note: _noteController.text.trim().isEmpty ? null : _noteController.text.trim(),
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      final repo = ref.read(travelRepositoryProvider);
      await repo.addTravel(travel);
      
      ref.invalidate(travelsStreamProvider);
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: const Text('Travel saved successfully'), backgroundColor: context.appColors.income),
        );
        context.go('/travel');
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to save travel: $e'), backgroundColor: context.appColors.expense),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _pickDate(bool isStart) async {
    final current = isStart ? _startDate : _endDate;
    final date = await showDatePicker(
      context: context,
      initialDate: current,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (date != null && mounted) {
      setState(() {
        if (isStart) {
          _startDate = date;
        } else {
          _endDate = date;
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final fDate = DateFormat('MMM d, yyyy');

    return Scaffold(
      backgroundColor: colors.background,
      appBar: AppBar(
        backgroundColor: colors.surface,
        elevation: 0,
        title: Text('Add Travel', style: TextStyle(color: colors.textPrimary)),
      ),
      body: _isLoading 
        ? Center(child: CircularProgressIndicator(color: colors.primary))
        : Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              TextFormField(
                controller: _titleController,
                decoration: InputDecoration(
                  labelText: 'Trip Title (e.g. Summer Vacation)',
                  labelStyle: TextStyle(color: colors.textSecondary),
                  enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: colors.border)),
                  focusedBorder: UnderlineInputBorder(borderSide: BorderSide(color: colors.primary)),
                ),
                style: TextStyle(color: colors.textPrimary),
                validator: (val) => val == null || val.isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _destinationController,
                decoration: InputDecoration(
                  labelText: 'Destination (e.g. Paris)',
                  labelStyle: TextStyle(color: colors.textSecondary),
                  enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: colors.border)),
                  focusedBorder: UnderlineInputBorder(borderSide: BorderSide(color: colors.primary)),
                ),
                style: TextStyle(color: colors.textPrimary),
                validator: (val) => val == null || val.isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 16),
              AppDropdownField<String>(
                decoration: InputDecoration(
                  labelText: 'Trip Type',
                  labelStyle: TextStyle(color: colors.textSecondary),
                  enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: colors.border)),
                  focusedBorder: UnderlineInputBorder(borderSide: BorderSide(color: colors.primary)),
                ),
                dropdownColor: colors.surface,
                style: TextStyle(color: colors.textPrimary),
                initialValue: _tripType,
                items: const [
                  DropdownMenuItem<String>(value: 'solo', child: Text('Solo')),
                  DropdownMenuItem<String>(value: 'family', child: Text('Family')),
                  DropdownMenuItem<String>(value: 'friends', child: Text('Friends')),
                  DropdownMenuItem<String>(value: 'business', child: Text('Business')),
                  DropdownMenuItem<String>(value: 'other', child: Text('Other')),
                ],
                onChanged: (val) {
                  if (val != null) setState(() => _tripType = val);
                },
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: InkWell(
                      onTap: () => _pickDate(true),
                      child: InputDecorator(
                        decoration: InputDecoration(
                          labelText: 'Start Date',
                          labelStyle: TextStyle(color: colors.textSecondary),
                          enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: colors.border)),
                        ),
                        child: Text(fDate.format(_startDate), style: TextStyle(color: colors.textPrimary)),
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: InkWell(
                      onTap: () => _pickDate(false),
                      child: InputDecorator(
                        decoration: InputDecoration(
                          labelText: 'End Date',
                          labelStyle: TextStyle(color: colors.textSecondary),
                          enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: colors.border)),
                        ),
                        child: Text(fDate.format(_endDate), style: TextStyle(color: colors.textPrimary)),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Text('Budget Amount', style: TextStyle(color: colors.textSecondary)),
              AmountInput(
                controller: _budgetController,
                color: colors.primary,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _peopleController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: 'Number of People',
                  labelStyle: TextStyle(color: colors.textSecondary),
                  enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: colors.border)),
                  focusedBorder: UnderlineInputBorder(borderSide: BorderSide(color: colors.primary)),
                ),
                style: TextStyle(color: colors.textPrimary),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _noteController,
                decoration: InputDecoration(
                  labelText: 'Note (Optional)',
                  labelStyle: TextStyle(color: colors.textSecondary),
                  enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: colors.border)),
                  focusedBorder: UnderlineInputBorder(borderSide: BorderSide(color: colors.primary)),
                ),
                style: TextStyle(color: colors.textPrimary),
              ),
              const SizedBox(height: 32),
              ElevatedButton(
                onPressed: _save,
                style: ElevatedButton.styleFrom(
                  backgroundColor: colors.primary,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                child: const Text('Save Travel'),
              ),
            ],
          ),
        ),
    );
  }
}
