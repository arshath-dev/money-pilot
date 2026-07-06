import 'package:flutter/material.dart';
import '../../../core/theme/app_colors_extension.dart';
import '../../../core/widgets/amount_input.dart';
import '../../../core/widgets/pickers/account_picker_field.dart';
import '../../../data/models/pending_payment_model.dart';
import '../../../core/utils/date_formatter.dart';

class LogPaymentResult {
  final double amount;
  final String accountId;
  final DateTime date;

  LogPaymentResult({
    required this.amount,
    required this.accountId,
    required this.date,
  });
}

class LogPaymentDialog extends StatefulWidget {
  final PendingPaymentModel pendingPayment;

  const LogPaymentDialog({super.key, required this.pendingPayment});

  @override
  State<LogPaymentDialog> createState() => _LogPaymentDialogState();
}

class _LogPaymentDialogState extends State<LogPaymentDialog> {
  final _amountController = TextEditingController();
  String? _accountId;
  DateTime _selectedDate = DateTime.now();
  late double _remaining;

  @override
  void initState() {
    super.initState();
    _remaining = widget.pendingPayment.remainingAmount ?? widget.pendingPayment.amount;
    _amountController.text = _remaining.toString();
  }

  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2000),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (date != null) {
      setState(() => _selectedDate = date);
    }
  }

  void _submit() {
    final amount = double.tryParse(_amountController.text) ?? 0.0;
    if (amount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Amount must be greater than 0')),
      );
      return;
    }
    if (amount > _remaining) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Amount cannot exceed remaining amount')),
      );
      return;
    }
    if (_accountId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select an account')),
      );
      return;
    }

    Navigator.of(context).pop(LogPaymentResult(
      amount: amount,
      accountId: _accountId!,
      date: _selectedDate,
    ));
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    
    return AlertDialog(
      backgroundColor: colors.surface,
      title: const Text('Log Payment', style: TextStyle(fontWeight: FontWeight.bold)),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Amount (Max: $_remaining)', style: TextStyle(color: colors.textSecondary)),
            AmountInput(
              controller: _amountController,
              color: colors.primary,
            ),
            const SizedBox(height: 16),
            AccountPickerField(
              selectedAccountId: _accountId,
              onChanged: (val) => setState(() => _accountId = val),
              excludeType: 'trading',
            ),
            const SizedBox(height: 16),
            InkWell(
              onTap: _pickDate,
              borderRadius: BorderRadius.circular(16),
              child: InputDecorator(
                decoration: InputDecoration(
                  labelText: 'Date',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
                ),
                child: Text(
                  DateFormatter.formatTransactionDate(_selectedDate),
                  style: TextStyle(color: colors.textPrimary, fontSize: 16),
                ),
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text('Cancel', style: TextStyle(color: colors.textSecondary)),
        ),
        FilledButton(
          onPressed: _submit,
          style: FilledButton.styleFrom(
            backgroundColor: colors.primary,
            foregroundColor: Colors.white,
          ),
          child: const Text('Log Payment'),
        ),
      ],
    );
  }
}
