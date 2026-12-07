import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';
import 'package:fluentui_system_icons/fluentui_system_icons.dart';
import '../../../core/theme/app_colors_extension.dart';
import '../../../core/widgets/amount_input.dart';
import '../../../core/widgets/searchable_picker.dart';
import '../../../data/models/travel_booking_model.dart';
import '../../../data/models/transaction_model.dart';
import '../../../data/repositories/providers.dart';
import '../../../core/utils/safe_list_utils.dart';
import '../../dashboard/providers/dashboard_provider.dart';
import '../providers/travel_details_provider.dart';
import '../../../core/widgets/app_dropdown_field.dart';

class AddTravelBookingScreen extends ConsumerStatefulWidget {
  final String travelId;
  const AddTravelBookingScreen({super.key, required this.travelId});

  @override
  ConsumerState<AddTravelBookingScreen> createState() => _AddTravelBookingScreenState();
}

class _AddTravelBookingScreenState extends ConsumerState<AddTravelBookingScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _amountController = TextEditingController();
  final _noteController = TextEditingController();
  
  String _bookingType = 'hotel';
  DateTime _bookingDate = DateTime.now();
  DateTime _travelDate = DateTime.now();
  bool _isPaid = false;
  String? _selectedAccountId;
  bool _isLoading = false;

  @override
  void dispose() {
    _titleController.dispose();
    _amountController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  void _save() async {
    if (!_formKey.currentState!.validate()) return;
    
    final amountText = _amountController.text.replaceAll(',', '');
    final amount = double.tryParse(amountText) ?? 0.0;
    
    if (amount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: const Text('Please enter a valid amount'), backgroundColor: context.appColors.expense),
      );
      return;
    }

    if (_isPaid && _selectedAccountId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: const Text('Please select an account for payment'), backgroundColor: context.appColors.expense),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final booking = TravelBookingModel(
        id: const Uuid().v4(),
        travelId: widget.travelId,
        title: _titleController.text.trim(),
        bookingType: _bookingType,
        amount: amount,
        bookingDate: _bookingDate,
        travelDate: _travelDate,
        paidStatus: _isPaid ? 'paid' : 'unpaid',
        accountId: _isPaid ? _selectedAccountId : null,
        note: _noteController.text.trim().isEmpty ? null : _noteController.text.trim(),
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      final repo = ref.read(travelBookingRepositoryProvider);
      
      if (_isPaid) {
        final tx = TransactionModel(
          id: const Uuid().v4(),
          type: 'expense',
          amount: amount,
          accountId: _selectedAccountId!,
          date: _bookingDate,
          title: _titleController.text.trim(),
          note: _noteController.text.trim().isEmpty ? null : _noteController.text.trim(),
          moneyAction: 'travelBooking',
          linkedTravelId: widget.travelId,
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        );
        await repo.markBookingPaid(booking, tx);
        // ref.invalidate(availableBalanceProvider);
        ref.invalidate(accountsProvider);
      } else {
        await repo.addBooking(booking);
      }
      
      ref.invalidate(travelDetailsProvider(widget.travelId));
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: const Text('Booking saved successfully'), backgroundColor: context.appColors.income),
        );
        context.pop();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to save booking: $e'), backgroundColor: context.appColors.expense),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _pickDate(bool isBooking) async {
    final current = isBooking ? _bookingDate : _travelDate;
    final date = await showDatePicker(
      context: context,
      initialDate: current,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (date != null && mounted) {
      setState(() {
        if (isBooking) {
          _bookingDate = date;
        } else {
          _travelDate = date;
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final fDate = DateFormat('MMM d, yyyy');
    
    final accountsAsync = ref.watch(accountsProvider);

    return Scaffold(
      backgroundColor: colors.background,
      appBar: AppBar(
        backgroundColor: colors.surface,
        elevation: 0,
        title: Text('Add Booking', style: TextStyle(color: colors.textPrimary)),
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
                  labelText: 'Title (e.g. Indigo Flight)',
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
                  labelText: 'Booking Type',
                  labelStyle: TextStyle(color: colors.textSecondary),
                  enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: colors.border)),
                  focusedBorder: UnderlineInputBorder(borderSide: BorderSide(color: colors.primary)),
                ),
                dropdownColor: colors.surface,
                style: TextStyle(color: colors.textPrimary),
                initialValue: _bookingType,
                items: const [
                  DropdownMenuItem<String>(value: 'flight', child: Text('Flight')),
                  DropdownMenuItem<String>(value: 'train', child: Text('Train')),
                  DropdownMenuItem<String>(value: 'bus', child: Text('Bus')),
                  DropdownMenuItem<String>(value: 'hotel', child: Text('Hotel')),
                  DropdownMenuItem<String>(value: 'activity', child: Text('Activity')),
                  DropdownMenuItem<String>(value: 'other', child: Text('Other')),
                ],
                onChanged: (val) {
                  if (val != null) setState(() => _bookingType = val);
                },
              ),
              const SizedBox(height: 16),
              Text('Amount', style: TextStyle(color: colors.textSecondary)),
              AmountInput(
                controller: _amountController,
                color: colors.primary,
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: InkWell(
                      onTap: () => _pickDate(true),
                      child: InputDecorator(
                        decoration: InputDecoration(
                          labelText: 'Booking Date',
                          labelStyle: TextStyle(color: colors.textSecondary),
                          enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: colors.border)),
                        ),
                        child: Text(fDate.format(_bookingDate), style: TextStyle(color: colors.textPrimary)),
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: InkWell(
                      onTap: () => _pickDate(false),
                      child: InputDecorator(
                        decoration: InputDecoration(
                          labelText: 'Travel Date',
                          labelStyle: TextStyle(color: colors.textSecondary),
                          enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: colors.border)),
                        ),
                        child: Text(fDate.format(_travelDate), style: TextStyle(color: colors.textPrimary)),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              SwitchListTile(
                title: Text('Already Paid?', style: TextStyle(color: colors.textPrimary)),
                value: _isPaid,
                activeThumbColor: colors.primary,
                contentPadding: EdgeInsets.zero,
                onChanged: (val) {
                  setState(() => _isPaid = val);
                },
              ),
              if (_isPaid) ...[
                const SizedBox(height: 16),
                accountsAsync.when(
                  skipLoadingOnReload: true,
                  data: (accounts) {
                    final cashBankAccounts = accounts.where((a) => a.type == 'cash' || a.type == 'bank').toList();
                    final selectedAccount = safeFirstWhere(
                      cashBankAccounts,
                      (a) => a.id == _selectedAccountId,
                    );
                    return ListTile(
                      title: Text(selectedAccount?.name ?? 'Select Payment Account', style: TextStyle(color: colors.textPrimary)),
                      trailing: Icon(FluentIcons.chevron_down_24_regular, color: colors.textSecondary),
                      onTap: () async {
                        final items = cashBankAccounts.map((a) => SearchablePickerItem(value: a.id, label: a.name)).toList();
                        final val = await showSearchablePicker<String>(
                          context: context,
                          title: 'Payment Account',
                          items: items,
                        );
                        if (val != null) {
                          setState(() => _selectedAccountId = val);
                        }
                      },
                    );
                  },
                  loading: () => const Center(child: CircularProgressIndicator()),
                  error: (e, st) => Text('Error loading accounts: $e', style: TextStyle(color: colors.expense)),
                ),
              ],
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
                child: const Text('Save Booking'),
              ),
            ],
          ),
        ),
    );
  }
}

Future<T?> showSearchablePicker<T>({
  required BuildContext context,
  required String title,
  required List<SearchablePickerItem<T>> items,
}) async {
  return showDialog<T>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(title),
      content: SingleChildScrollView(
        child: Column(
          children: items.map((e) => ListTile(
            title: Text(e.label),
            onTap: () => Navigator.of(context).pop(e.value),
          )).toList(),
        ),
      ),
    ),
  );
}
