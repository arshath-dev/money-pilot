import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fluentui_system_icons/fluentui_system_icons.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';
import '../providers/pending_payments_provider.dart';
import '../providers/pending_payment_details_provider.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors_extension.dart';
import '../../../data/models/pending_payment_model.dart';
import '../../../data/repositories/providers.dart';



class AddPendingPaymentScreen extends ConsumerStatefulWidget {
  final String? linkedTravelId;
  final String? paymentId;
  final String? linkedProjectId;
  final String? linkedClientId;
  final String? initialType;
  final double? initialAmount;
  final String? initialTitle;
  final String? initialNote;
  final String? initialPersonName;
  final DateTime? initialDueDate;

  const AddPendingPaymentScreen({
    super.key,
    this.linkedTravelId,
    this.paymentId,
    this.linkedProjectId,
    this.linkedClientId,
    this.initialType,
    this.initialAmount,
    this.initialTitle,
    this.initialNote,
    this.initialPersonName,
    this.initialDueDate,
  });

  @override
  ConsumerState<AddPendingPaymentScreen> createState() => _AddPendingPaymentScreenState();
}

class _AddPendingPaymentScreenState extends ConsumerState<AddPendingPaymentScreen> {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  final _personController = TextEditingController();
  final _noteController = TextEditingController();
  
  String _type = 'payable'; // 'payable' or 'receivable'
  DateTime _dueDate = DateTime.now().add(const Duration(days: 7));
  bool _isLoading = false;
  String? _selectedClientId;
  String? _selectedProjectId;
  PendingPaymentModel? _existing;

  bool get _isEditing => widget.paymentId != null;

  @override
  void initState() {
    super.initState();
    if (_isEditing) {
      _loadExisting();
    }
    if (widget.initialType != null) _type = widget.initialType!;
    if (widget.initialAmount != null) _amountController.text = widget.initialAmount.toString();
    if (widget.initialPersonName != null) _personController.text = widget.initialPersonName!;
    
    final noteParts = <String>[];
    if (widget.initialTitle != null && widget.initialTitle!.isNotEmpty) noteParts.add(widget.initialTitle!);
    if (widget.initialNote != null && widget.initialNote!.isNotEmpty) noteParts.add(widget.initialNote!);
    if (noteParts.isNotEmpty) _noteController.text = noteParts.join(' - ');
    
    if (widget.initialDueDate != null) _dueDate = widget.initialDueDate!;
    _selectedClientId = widget.linkedClientId;
    _selectedProjectId = widget.linkedProjectId;

    if (_selectedProjectId != null) {
      _loadProjectContext();
    }
  }

  Future<void> _loadExisting() async {
    final existing = await ref
        .read(pendingPaymentRepositoryProvider)
        .getPendingPaymentById(widget.paymentId!);
    if (existing == null || !mounted) return;
    setState(() {
      _existing = existing;
      _type = existing.type;
      _amountController.text = existing.amount.toString();
      _personController.text = existing.personOrClient;
      _noteController.text = existing.note ?? '';
      _dueDate = existing.dueDate;
      _selectedClientId = existing.linkedClientId;
      _selectedProjectId = existing.linkedProjectId;
    });
  }

  Future<void> _loadProjectContext() async {
    try {
      final projectRepo = ref.read(projectRepositoryProvider);
      final project = await projectRepo.getProjectById(_selectedProjectId!);
      if (project != null && mounted) {
        setState(() {
          _selectedClientId = project.clientId;
          _type = 'receivable';
        });
        
        final clientRepo = ref.read(clientRepositoryProvider);
        final client = await clientRepo.getClientById(project.clientId);
        if (client != null && mounted) {
          setState(() {
            _personController.text = client.name;
          });
        }
      }
    } catch (_) {}
  }

  @override
  void dispose() {
    _amountController.dispose();
    _personController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  void _save() async {
    if (!_formKey.currentState!.validate()) return;
    
    final amountText = _amountController.text.replaceAll(',', '');
    final amount = double.tryParse(amountText);
    
    if (amount == null || amount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: const Text('Please enter a valid amount'), backgroundColor: context.appColors.expense),
      );
      return;
    }

    setState(() => _isLoading = true);
    
    try {
      final repo = ref.read(pendingPaymentRepositoryProvider);
      final note = _noteController.text.trim().isEmpty ? null : _noteController.text.trim();
      final existing = _existing;

      if (existing != null) {
        // Keep what has already been paid: shift the remaining balance by the
        // change in the total amount.
        final alreadyPaid = existing.amount - (existing.remainingAmount ?? existing.amount);
        final newRemaining = (amount - alreadyPaid).clamp(0.0, double.infinity).toDouble();
        final newStatus = newRemaining == 0
            ? 'paid'
            : (alreadyPaid > 0 ? 'partial' : (existing.status == 'paid' ? 'pending' : existing.status));
        await repo.updatePendingPayment(PendingPaymentModel(
          id: existing.id,
          type: _type,
          personOrClient: _personController.text.trim(),
          amount: amount,
          remainingAmount: alreadyPaid > 0 ? newRemaining : null,
          dueDate: _dueDate,
          status: newStatus,
          linkedTransactionId: existing.linkedTransactionId,
          linkedTravelId: existing.linkedTravelId,
          linkedClientId: _selectedClientId,
          linkedProjectId: _selectedProjectId,
          note: note,
          createdAt: existing.createdAt,
          updatedAt: DateTime.now(),
          remoteId: existing.remoteId,
          syncStatus: existing.syncStatus,
          lastSyncedAt: existing.lastSyncedAt,
          deletedAt: existing.deletedAt,
          deviceId: existing.deviceId,
        ));
      } else {
        await repo.insertPendingPayment(PendingPaymentModel(
          id: const Uuid().v4(),
          type: _type,
          personOrClient: _personController.text.trim(),
          amount: amount,
          dueDate: _dueDate,
          status: 'pending',
          linkedTravelId: widget.linkedTravelId,
          linkedClientId: _selectedClientId,
          linkedProjectId: _selectedProjectId,
          note: note,
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
          syncStatus: 'pending',
        ));
      }

      ref.invalidate(pendingPaymentsProvider);
      if (existing != null) ref.invalidate(pendingPaymentDetailsProvider(existing.id));
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(_isEditing ? 'Pending payment updated' : 'Pending payment saved successfully'), backgroundColor: context.appColors.income),
        );
        context.pop();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to save: $e'), backgroundColor: context.appColors.expense),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _pickDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _dueDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.dark(
              primary: context.appColors.primary,
              onPrimary: context.appColors.textPrimary,
              surface: context.appColors.surface,
              onSurface: context.appColors.textPrimary,
            ),
          ),
          child: child!,
        );
      },
    );

    if (date != null) {
      setState(() => _dueDate = date);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    
    
    
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Edit Pending Payment' : 'Add Pending Payment', style: const TextStyle(fontWeight: FontWeight.w600)),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Type Toggle
              Container(
                height: 48,
                decoration: BoxDecoration(
                  color: colors.surface,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: colors.border),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: GestureDetector(
                        onTap: () => setState(() => _type = 'payable'),
                        child: Container(
                          decoration: BoxDecoration(
                            color: _type == 'payable' ? colors.expense.withValues(alpha: 0.1) : Colors.transparent,
                            borderRadius: const BorderRadius.horizontal(left: Radius.circular(12)),
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            'I have to pay',
                            style: TextStyle(
                              color: _type == 'payable' ? colors.expense : colors.textSecondary,
                              fontWeight: _type == 'payable' ? FontWeight.bold : FontWeight.normal,
                            ),
                          ),
                        ),
                      ),
                    ),
                    Expanded(
                      child: GestureDetector(
                        onTap: () => setState(() => _type = 'receivable'),
                        child: Container(
                          decoration: BoxDecoration(
                            color: _type == 'receivable' ? colors.income.withValues(alpha: 0.1) : Colors.transparent,
                            borderRadius: const BorderRadius.horizontal(right: Radius.circular(12)),
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            'I will receive',
                            style: TextStyle(
                              color: _type == 'receivable' ? colors.income : colors.textSecondary,
                              fontWeight: _type == 'receivable' ? FontWeight.bold : FontWeight.normal,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              
              TextFormField(
                controller: _amountController,
                style: TextStyle(color: colors.textPrimary),
                decoration: InputDecoration(
                  labelText: 'Amount',
                  prefixIcon: Icon(FluentIcons.money_24_regular, color: colors.textSecondary),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                validator: (value) => value == null || value.isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 16),
              
              TextFormField(
                controller: _personController,
                style: TextStyle(color: colors.textPrimary),
                decoration: InputDecoration(
                  labelText: _type == 'payable' ? 'To Whom' : 'From Whom',
                  prefixIcon: Icon(FluentIcons.person_24_regular, color: colors.textSecondary),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
                validator: (value) => value == null || value.trim().isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 16),
              
              InkWell(
                onTap: _pickDate,
                borderRadius: BorderRadius.circular(12),
                child: InputDecorator(
                  decoration: InputDecoration(
                    labelText: 'Due Date',
                    prefixIcon: Icon(FluentIcons.calendar_ltr_24_regular, color: colors.textSecondary),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  child: Text(
                    DateFormat.yMMMd().format(_dueDate),
                    style: TextStyle(color: colors.textPrimary),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              
              const SizedBox.shrink(),
              const SizedBox(height: 16),
              
              TextFormField(
                controller: _noteController,
                style: TextStyle(color: colors.textPrimary),
                maxLines: 3,
                decoration: InputDecoration(
                  labelText: 'Note (Optional)',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
              
              const SizedBox(height: 32),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _save,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: colors.primary,
                    foregroundColor: context.appColors.textPrimary,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                  child: _isLoading
                      ? SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2, color: context.appColors.textPrimary))
                      : Text(_isEditing ? 'Update Pending Payment' : 'Save Pending Payment', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
